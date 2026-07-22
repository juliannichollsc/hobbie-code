import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nichollsflut/data/network/auth_token_store.dart';
import 'package:nichollsflut/data/repositories/in_memory_auth_repository.dart';
import 'package:nichollsflut/design/app_theme.dart';
import 'package:nichollsflut/domain/auth/auth_models.dart';
import 'package:nichollsflut/il8n/app_localizations.dart';
import 'package:nichollsflut/screens/login/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthTokenStore tokenStore;
  late InMemoryAuthRepository authRepository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tokenStore = AuthTokenStore(await SharedPreferences.getInstance());
    authRepository = InMemoryAuthRepository(tokenStore: tokenStore);
  });

  Widget wrap(Widget child) {
    return testServicesScope(
      tokenStore: tokenStore,
      authRepository: authRepository,
      child: MaterialApp(
        theme: AppTheme.dark(),
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('renders its fields and primary action', (tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    });

    testWidgets('rejects a malformed email instead of submitting',
        (tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.enterText(find.byType(TextFormField).last, 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(tokenStore.isAuthenticated.value, isFalse);
    });

    testWidgets('rejects a password below the minimum length', (tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
      await tester.enterText(find.byType(TextFormField).last, '123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Use at least 6 characters'), findsOneWidget);
    });

    testWidgets('valid credentials open a session', (tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
      await tester.enterText(find.byType(TextFormField).last, 'secret123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(tokenStore.isAuthenticated.value, isTrue);
    });
  });

  group('InMemoryAuthRepository', () {
    test('registration requires verification before issuing a token', () async {
      final session = await authRepository.register(
        const RegistrationDetails(
          firstName: 'Ada',
          lastName: 'Lovelace',
          phone: '+57 300 000 0000',
          email: 'ada@example.com',
          password: 'secret123',
        ),
      );

      expect(session.requiresVerification, isTrue);
      expect(session.accessToken, isEmpty);
      expect(tokenStore.isAuthenticated.value, isFalse);
    });

    test('the right code completes verification', () async {
      final session = await authRepository.verifyCode(
        email: 'ada@example.com',
        code: InMemoryAuthRepository.verificationCode,
      );

      expect(session.accessToken, isNotEmpty);
      expect(tokenStore.isAuthenticated.value, isTrue);
    });

    test('logging out clears the session', () async {
      await authRepository.logIn(
        const Credentials(email: 'a@b.co', password: 'secret123'),
      );
      expect(tokenStore.isAuthenticated.value, isTrue);

      await authRepository.logOut();
      expect(tokenStore.isAuthenticated.value, isFalse);
    });
  });
}
