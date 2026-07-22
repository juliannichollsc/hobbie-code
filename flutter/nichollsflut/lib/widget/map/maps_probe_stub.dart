/// Mobile and desktop implementation of the web-only script probe.
///
/// There is no JavaScript to look for off the web, so this is never consulted;
/// it exists so the conditional import in `maps_probe.dart` resolves on every
/// platform.
bool isMapsScriptLoaded() => true;
