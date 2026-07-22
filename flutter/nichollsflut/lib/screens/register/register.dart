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
import '../../widget/shared/avatarpicker.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = AppLocalizations.of(context)!;
    final repository = AppServices.of(context).authRepository;
    final email = _emailController.text.trim();

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await repository.register(
        RegistrationDetails(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: email,
          password: _passwordController.text,
        ),
      );

      if (!mounted) return;
      // The email is carried in the URL so the verify screen is deep-linkable
      // and survives a restart mid-flow.
      context.push('${AppRoutes.verify}?email=${Uri.encodeComponent(email)}');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = ErrorMessages.forException(l10n, error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AuthScaffold(
      title: l10n.createAccount,
      subtitle: l10n.joinToStart,
      header: const AvatarPicker(radius: 56),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...staggered(context, [
              AppTextField(
                label: l10n.name,
                hint: l10n.enterYourName,
                controller: _firstNameController,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.givenName],
                required: true,
                validator: (value) => _required(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.lastName,
                hint: l10n.enterYourLastName,
                controller: _lastNameController,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.familyName],
                required: true,
                validator: (value) => _required(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.phone,
                hint: l10n.enterYourPhone,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                required: true,
                validator: (value) => _required(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.email,
                hint: l10n.enterYourEmail,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                required: true,
                validator: (value) => _email(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.password,
                hint: l10n.enterYourPassword,
                controller: _passwordController,
                keyboardType: TextInputType.visiblePassword,
                autofillHints: const [AutofillHints.newPassword],
                obscurable: true,
                required: true,
                validator: (value) => _password(l10n, value),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.confirmPassword,
                hint: l10n.enterYourConfirmPassword,
                controller: _confirmPasswordController,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.done,
                obscurable: true,
                required: true,
                onSubmitted: (_) => _submit(),
                validator: (value) => value == _passwordController.text
                    ? null
                    : l10n.passwordsDoNotMatch,
              ),
            ], startIndex: 2),

            const SizedBox(height: AppSpacing.xl),
            AuthErrorBanner(message: _errorMessage),

            AppPrimaryButton(
              label: l10n.register,
              loading: _submitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextAction(
              label: l10n.alreadyHaveAccountLogin,
              onPressed: () => context.go(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }

  static String? _required(AppLocalizations l10n, String? value) {
    return (value?.trim().isEmpty ?? true) ? l10n.fieldRequired : null;
  }

  static String? _email(AppLocalizations l10n, String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.fieldRequired;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : l10n.invalidEmail;
  }

  static String? _password(AppLocalizations l10n, String? value) {
    if (value == null || value.isEmpty) return l10n.fieldRequired;
    return value.length < 6 ? l10n.passwordTooShort : null;
  }
}
