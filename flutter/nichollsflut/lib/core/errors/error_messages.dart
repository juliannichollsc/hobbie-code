import '../../data/network/api_exception.dart';
import '../../il8n/app_localizations.dart';

/// Turns a failure into text the user can act on.
///
/// The data layer speaks in [ApiErrorKind] and short field-error keys; this is
/// the single place those become localised sentences, so a new language needs
/// no changes anywhere else.
abstract final class ErrorMessages {
  /// A sentence describing [error] as a whole.
  ///
  /// A server-supplied message wins when there is one — it is more specific
  /// than anything that can be written ahead of time.
  static String forException(AppLocalizations l10n, Object error) {
    if (error is! ApiException) return l10n.errorUnknown;

    final serverMessage = error.message;
    if (serverMessage != null && serverMessage.trim().isNotEmpty) {
      return serverMessage;
    }

    return switch (error.kind) {
      ApiErrorKind.network => l10n.errorNetwork,
      ApiErrorKind.timeout => l10n.errorTimeout,
      ApiErrorKind.unauthorized => l10n.errorUnauthorized,
      ApiErrorKind.server => l10n.errorServer,
      ApiErrorKind.notFound ||
      ApiErrorKind.validation ||
      ApiErrorKind.cancelled ||
      ApiErrorKind.unknown =>
        l10n.errorUnknown,
    };
  }

  /// Resolves a per-field key returned by the backend.
  ///
  /// Unrecognised keys are passed through rather than swallowed: an English
  /// message from the server beats showing nothing at all.
  static String forFieldKey(AppLocalizations l10n, String key) {
    return switch (key) {
      'invalidEmail' => l10n.invalidEmail,
      'passwordTooShort' => l10n.passwordTooShort,
      'passwordsDoNotMatch' => l10n.passwordsDoNotMatch,
      'invalidCode' => l10n.invalidCode,
      'fieldRequired' => l10n.fieldRequired,
      _ => key,
    };
  }

  /// Resolves a route-planning failure key from `NavigationState.errorKey`.
  static String forRouteKey(AppLocalizations l10n, String key) {
    return switch (key) {
      'routeNoPathFound' => l10n.routeNoPathFound,
      'routeSameOriginDestination' => l10n.routeSameOriginDestination,
      'routePlanningFailed' => l10n.routePlanningFailed,
      _ => l10n.errorUnknown,
    };
  }
}
