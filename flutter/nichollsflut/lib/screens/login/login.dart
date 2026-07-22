import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/error_messages.dart';
import '../../data/network/api_exception.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_spacing.dart';
import '../../domain/auth/auth_models.dart';
import '../../il8n/app_localizations.dart';
import '../../main.dart';
import '../../routes/route.dart';
import '../../widget/shared/app_form.dart';
import '../../widget/shared/auth_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = AppLocalizations.of(context)!;
    final repository = AppServices.of(context).authRepository;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await repository.logIn(
        Credentials(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
      // The router redirects on the session change, so there is nothing to
      // navigate to explicitly here.
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _messageFor(l10n, error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// A field-specific message beats the generic one when the server gave us
  /// something that precise.
  String _messageFor(AppLocalizations l10n, ApiException error) {
    if (error.fieldErrors.isNotEmpty) {
      return ErrorMessages.forFieldKey(l10n, error.fieldErrors.values.first);
    }
    return ErrorMessages.forException(l10n, error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AuthScaffold(
      title: l10n.welcomeBack,
      subtitle: l10n.signInToContinue,
      header: const _LoginAvatar(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...staggered(context, [
              AppTextField(
                label: l10n.email,
                hint: l10n.enterYourEmail,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                required: true,
                validator: (value) => _validateEmail(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.password,
                hint: l10n.enterYourPassword,
                controller: _passwordController,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                obscurable: true,
                required: true,
                onSubmitted: (_) => _submit(),
                validator: (value) => _validatePassword(l10n, value),
              ),
            ], startIndex: 2),

            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppTextAction(
                label: l10n.forgotPassword,
                onPressed: () {},
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AuthErrorBanner(message: _errorMessage),

            AppPrimaryButton(
              label: l10n.login,
              loading: _submitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextAction(
              label: l10n.dontHaveAccountSignUp,
              onPressed: () => context.push(AppRoutes.register),
            ),
          ],
        ),
      ),
    );
  }

  static String? _validateEmail(AppLocalizations l10n, String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.fieldRequired;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return l10n.invalidEmail;
    }
    return null;
  }

  static String? _validatePassword(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    if (value.length < 6) return l10n.passwordTooShort;
    return null;
  }
}

class _LoginAvatar extends StatelessWidget {
  const _LoginAvatar();

  @override
  Widget build(BuildContext context) {
    return const CircleAvatar(
      radius: 64,
      backgroundColor: Colors.transparent,
      backgroundImage: AssetImage('assets/resources/imgs/pic_1.jpg'),
    ).surfaceEntrance(context);
  }
}
