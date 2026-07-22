import 'package:flutter/widgets.dart';
import 'package:nichollsflut/core/di/service_locator.dart';
import 'package:nichollsflut/data/network/api_client.dart';
import 'package:nichollsflut/data/network/auth_token_store.dart';
import 'package:nichollsflut/domain/auth/auth_repository.dart';
import 'package:nichollsflut/domain/navigation/navigation_controller.dart';
import 'package:nichollsflut/domain/navigation/place.dart';
import 'package:nichollsflut/main.dart';

/// Wraps [child] in an [AppServices] scope backed by test dependencies.
///
/// Screens read their repositories from the scope rather than from a global,
/// which is what lets a widget test pump one in isolation with no bootstrap.
Widget testServicesScope({
  required AuthTokenStore tokenStore,
  required AuthRepository authRepository,
  required Widget child,
  PlacesRepository? placesRepository,
  NavigationController? navigationController,
}) {
  return AppServices(
    services: ServiceLocator.forTesting(
      tokenStore: tokenStore,
      apiClient: ApiClient(tokenStore: tokenStore),
      authRepository: authRepository,
      placesRepository: placesRepository,
      navigationController: navigationController,
    ),
    child: child,
  );
}
