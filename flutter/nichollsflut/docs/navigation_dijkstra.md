# Routing and trip simulation

How a route gets from two taps in a bottom sheet to a marker driving a polyline.
This document covers the two pieces with real algorithmic content: the shortest
path search and the playback that follows it.

---

## The pipeline

```
TripPlannerSheet          user picks an origin and a destination (Place)
        ↓
NavigationController      planRoute()
        ↓
RouteGraphRepository      loadGraph()          → NavigationGraph
        ↓
        ·                 nearest node to each endpoint (Geo.distance)
        ↓
DijkstraRouteService      compute()            → NavigationPath
        ↓
        ·                 polyline = origin + path nodes + destination
        ↓
NavigationState           immutable snapshot the UI renders
        ↓
RouteMap / TripPanel      polylines, markers, metrics
        ↓
RouteSimulator            samples along the polyline, 60 fps
```

Everything above `RouteMap` is Flutter-free except for `ValueNotifier`, which is
why the routing and the simulation can be unit-tested without a map on screen.

---

## The graph

`MedellinNetwork` declares 17 landmarks and 21 undirected connections between
them. Each connection becomes **two** directed `NavigationEdge`s, weighted by
the haversine distance between its endpoints.

Weighting by ground distance rather than by raw degrees matters: a degree of
longitude is not a degree of latitude, and at Medellín's latitude the error is
about 0.5%. Small, but it is the kind of thing that silently picks the wrong
route once the graph is dense enough for two candidates to be close.

The topology is deliberately **not** a chain. Several pairs have more than one
viable path — `estadio → parque_lleras` can go through the centre or down
through Belén — so Dijkstra has an actual decision to make rather than returning
the only option available.

---

## Dijkstra

`DijkstraRouteServiceImpl` is a textbook implementation with a binary min-heap.

**Why a heap for 17 nodes.** It is not needed. A linear scan for the minimum
would be indistinguishable at this size. The heap is there because it costs
about forty lines, and it means the complexity is `O((V + E) log V)` instead of
`O(V²)` if the graph is ever served from a backend with thousands of nodes.

Details worth noting:

- The `visited` set is checked on pop, not on push. A node can be pushed several
  times with decreasing priorities; the stale entries are discarded when they
  come out. This avoids needing a decrease-key operation on the heap.
- The search stops as soon as the destination is popped. Once it comes off the
  heap its distance is final, so continuing would only relax nodes nobody asked
  about.
- The path is rebuilt backwards through a predecessor map. If a predecessor
  chain breaks, the method returns `null` rather than a partial route — a
  half-path drawn on a map is worse than no path.
- Identical endpoints return a single-point path of weight zero instead of
  `null`, so callers do not have to special-case "you are already there".

It returns `null` when an endpoint is not in the graph, when no path connects the
two, or when reconstruction fails.

---

## Endpoint snapping

Users pick *places*, and a place is not necessarily a graph node. Both endpoints
are snapped to the nearest node by ground distance before the search runs.

The drawn polyline is then assembled as:

```
origin.position + [path nodes...] + destination.position
```

so the line visibly starts and ends at the pins the user placed, instead of
detaching from them by however far the snap moved. Consecutive points closer
than one metre are dropped, because a zero-length segment is a division by zero
waiting to happen in the simulator.

---

## The simulator

This is the part that is easy to get wrong.

**The naive approach.** Move the marker from `points[i]` to `points[i+1]` over a
fixed duration per segment. It is three lines and it looks broken: a 3 km leg and
an 80 m leg both take the same time, so the marker crawls across one and
teleports across the other. Real routes have wildly uneven segment lengths.

**What `RouteSimulator` does instead.** On construction it walks the polyline
once and builds a cumulative-distance table:

```
cumulative = [0, d₀, d₀+d₁, d₀+d₁+d₂, ...]
```

Progress is then a fraction of the route's **total length**, not of its point
count. `sampleAt(t)`:

1. converts `t` into a target distance, `total × t`
2. scans for the segment whose cumulative range contains that distance
3. interpolates linearly inside that segment
4. returns the segment's bearing as the heading

The apparent speed stays constant regardless of how the points are distributed.
There is a test for exactly this: on a route whose first leg is ~90% of the
journey, `sampleAt(0.5)` must land *inside* that first leg. An index-based
implementation would already be on the second one.

**Timing.** A `Stopwatch` plus a 16 ms `Timer` (~60 fps). Progress is
`banked + elapsed / playbackDuration`, where `banked` is whatever accumulated
before the last pause. That is what makes pause/resume continue from where the
vehicle stopped rather than restarting the clock.

**Time compression.** The ETA shown to the user is the honest one — distance at
`averageSpeedKmh = 32`. Playback divides that by `timeScale = 90` and clamps the
result to 8–40 seconds, so a 25-minute route is watchable in under half a minute
and a two-block route still lasts long enough to see.

**Linear interpolation, not spherical.** Adjacent nodes are kilometres apart at
most, where the difference between a rhumb line and a great circle is far below
one rendered pixel. Spherical interpolation on every one of 60 frames per second
would be paying for precision nobody can perceive.

---

## Rendering

`RouteMap` is a pure view of `NavigationController`. It plans nothing and
advances nothing; it renders whatever `NavigationState` currently holds.

**Two polylines, not one.** The full route is drawn underneath in the accent
colour; the covered portion is drawn on top in a muted grey, ending at the
vehicle's exact interpolated position. How much of the trip is left becomes
readable without looking at the numbers.

**Camera.** Framing and following are different jobs:

- a newly planned route is framed in full with `animateCamera` + `newLatLngBounds`
- a running trip is followed with `moveCamera`, tilted 45° and rotated to the
  vehicle's heading

Following is throttled to one update every 220 ms. At 60 fps the platform view
cannot consume camera animations as fast as the simulator produces samples, and
queuing them makes the camera lag behind the marker it is supposed to be
following.

**The vehicle marker only exists once a trip is under way.** Showing it on a
merely planned route would imply movement that has not started.

---

## Cost

No paid Google API is involved on mobile: the graph, the search, the distances
and the place catalogue are all local. See the cost table in the README, and note
the caveat there about the web build.
