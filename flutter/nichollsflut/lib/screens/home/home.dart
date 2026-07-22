import 'package:flutter/material.dart';

import '../../design/tokens/app_spacing.dart';
import '../../domain/navigation/navigation_controller.dart';
import '../../domain/navigation/navigation_state.dart';
import '../../il8n/app_localizations.dart';
import '../../main.dart';
import '../../widget/map/map_unavailable_view.dart';
import '../../widget/map/maps_probe.dart';
import '../../widget/map/route_map.dart';
import '../../widget/map/trip_panel.dart';
import '../../widget/map/trip_planner_sheet.dart';
import '../../widget/shared/content_column.dart';

/// The map screen: plan a route, then watch it being driven.
///
/// The screen wires the map, the panel and the planner together but holds no
/// trip state of its own — that lives in [NavigationController], so a trip
/// survives switching tabs and can be driven from anywhere.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<RouteMapState> _mapKey = GlobalKey<RouteMapState>();

  NavigationController get _controller =>
      AppServices.of(context).navigationController;

  Future<void> _openPlanner() async {
    final services = AppServices.of(context);
    final state = _controller.value;

    final selection = await showTripPlannerSheet(
      context,
      repository: services.placesRepository,
      initialOrigin: state.origin,
      initialDestination: state.destination,
    );
    if (selection == null) return;

    await _controller.planRoute(
      origin: selection.origin,
      destination: selection.destination,
    );
  }

  void _showLocationUnavailable() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.locationUnavailable)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Without a Maps key the map widget would throw and Flutter would paint a
    // red error box over the whole screen. The placeholder takes its place and
    // the rest of the screen — planning, simulation, metrics — keeps working.
    final mapAvailable = MapsProbe.isAvailable;

    // The shell's navigation bar floats over the body, so the panel has to
    // clear it explicitly or it renders underneath.
    final bottomInset = MediaQuery.paddingOf(context).bottom + 96;

    return ValueListenableBuilder<NavigationState>(
      valueListenable: _controller,
      builder: (context, state, _) {
        final panel = ContentColumn(
          child: TripPanel(
            state: state,
            onPlan: _openPlanner,
            onStart: _controller.startNavigation,
            onPause: _controller.pauseNavigation,
            onRestart: _controller.restart,
            onClear: _controller.clear,
          ),
        );

        // Floating the panel over the map is right: the map is the content, and
        // covering a corner of it costs nothing. Floating it over the
        // placeholder is not — there the card *is* the content, and the panel
        // lands on top of the very instructions it is covering. So without a
        // map the two are stacked in a column instead of overlaid.
        if (!mapAvailable) {
          return Column(
            children: [
              const Expanded(child: MapUnavailableView()),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenGutter,
                  AppSpacing.lg,
                  AppSpacing.screenGutter,
                  bottomInset,
                ),
                child: panel,
              ),
            ],
          );
        }

        return Stack(
          children: [
            Positioned.fill(
              child: RouteMap(
                key: _mapKey,
                controller: _controller,
                onLocationUnavailable: _showLocationUnavailable,
              ),
            ),

            // Map controls step aside while the trip is playing, so nothing
            // competes with the route for attention.
            Positioned(
              right: AppSpacing.lg,
              top: AppSpacing.lg,
              child: MapControlsFader(
                visible: !state.isMoving,
                child: Column(
                  children: [
                    MapControlButton(
                      icon: Icons.my_location,
                      tooltip: l10n.myLocation,
                      onPressed: () => _mapKey.currentState?.goToMyLocation(),
                    ),
                    if (state.hasRoute) ...[
                      const SizedBox(height: AppSpacing.md),
                      MapControlButton(
                        icon: Icons.zoom_out_map,
                        tooltip: l10n.tripReady,
                        onPressed: () =>
                            _mapKey.currentState?.recentreOnRoute(),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            Positioned(
              left: AppSpacing.screenGutter,
              right: AppSpacing.screenGutter,
              bottom: bottomInset,
              child: panel,
            ),
          ],
        );
      },
    );
  }
}
