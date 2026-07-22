import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import 'maps_probe_stub.dart'
    if (dart.library.js_interop) 'maps_probe_web.dart';

/// Whether the map can actually be rendered on this device right now.
///
/// The two platforms fail differently, and the difference matters:
///
/// * On **web**, `google_maps_flutter_web` needs the Maps JavaScript API
///   loaded by a `<script>` tag in `web/index.html`. If it is missing, building
///   the map widget throws `Cannot read properties of undefined (reading
///   'maps')` and the user gets a red error box. So we probe for it first.
/// * On **Android and iOS**, a missing key does not throw — the SDK renders a
///   blank grey tile and logs an authorisation failure. There is no reliable
///   way to detect that from Dart, so the decision is left to a build flag.
///
/// Either way the app degrades to [MapUnavailableView] instead of an error.
abstract final class MapsProbe {
  /// True when a map widget can be built safely.
  static bool get isAvailable {
    // An explicit opt-out wins on every platform, which is what lets the
    // placeholder be demonstrated without removing a working key.
    if (!AppConfig.mapsEnabled) return false;
    if (kIsWeb) return isMapsScriptLoaded();
    return true;
  }
}
