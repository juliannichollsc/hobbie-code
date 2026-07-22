import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Whether the Maps JavaScript API finished loading.
///
/// `google_maps_flutter_web` reads `google.maps` while building the map widget,
/// so if the `<script>` tag is absent from `web/index.html` — or its key is
/// rejected — that read throws and Flutter paints a red error box. Checking for
/// the object first turns that crash into a placeholder.
///
/// The lookup goes through [globalContext] rather than an `@JS('google')`
/// binding on purpose: a binding compiles to a bare identifier read, which
/// raises `ReferenceError` when the global was never declared. A property read
/// on the global object just yields null.
bool isMapsScriptLoaded() {
  if (!globalContext.has('google')) return false;

  final google = globalContext['google'];
  if (google == null || !google.isA<JSObject>()) return false;

  return (google as JSObject).has('maps');
}
