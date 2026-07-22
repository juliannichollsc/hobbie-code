import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/errors/error_messages.dart';
import '../../data/network/api_exception.dart';
import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../../main.dart';
import '../../widget/shared/app_form.dart';
import '../../widget/shared/auth_scaffold.dart';

/// Email confirmation: six digits, then the account is usable.
class VerifyScreen extends StatefulWidget {
  /// Carried through the route so the code can be checked against the address
  /// it was sent to.
  final String email;

  const VerifyScreen({super.key, required this.email});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  static const int _codeLength = 6;

  late final List<TextEditingController> _controllers = List.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _focusNodes = List.generate(
    _codeLength,
    (_) => FocusNode(),
  );

  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  bool get _complete => _code.length == _codeLength;

  /// Handles typing, deleting and pasting in one place.
  ///
  /// Pasting a whole code into any box fills the rest of them, which is what
  /// people actually do with a code copied from their inbox.
  void _onChanged(int index, String value) {
    if (value.length > 1) {
      _distribute(index, value);
      return;
    }

    if (value.isNotEmpty && index < _codeLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    setState(() => _errorMessage = null);
    if (_complete) _submit();
  }

  void _distribute(int startIndex, String pasted) {
    final digits = pasted.replaceAll(RegExp(r'\D'), '');
    for (var i = 0; i < digits.length && startIndex + i < _codeLength; i++) {
      _controllers[startIndex + i].text = digits[i];
    }

    final lastFilled =
        (startIndex + digits.length - 1).clamp(0, _codeLength - 1);
    _focusNodes[lastFilled].requestFocus();

    setState(() => _errorMessage = null);
    if (_complete) _submit();
  }

  /// Backspace in an empty box steps back and clears the previous one, so a
  /// mistyped code can be erased by holding a single key.
  KeyEventResult _onKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.backspace) {
      return KeyEventResult.ignored;
    }
    if (_controllers[index].text.isNotEmpty || index == 0) {
      return KeyEventResult.ignored;
    }

    _controllers[index - 1].clear();
    _focusNodes[index - 1].requestFocus();
    setState(() {});
    return KeyEventResult.handled;
  }

  Future<void> _submit() async {
    if (_submitting || !_complete) return;

    final l10n = AppLocalizations.of(context)!;
    final repository = AppServices.of(context).authRepository;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await repository.verifyCode(email: widget.email, code: _code);
      // The session change redirects into the app; nothing to push here.
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.fieldErrors.isNotEmpty
            ? ErrorMessages.forFieldKey(l10n, error.fieldErrors.values.first)
            : ErrorMessages.forException(l10n, error);
        for (final controller in _controllers) {
          controller.clear();
        }
      });
      _focusNodes.first.requestFocus();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repository = AppServices.of(context).authRepository;

    try {
      await repository.resendCode(widget.email);
      messenger.showSnackBar(SnackBar(content: Text(l10n.codeResent)));
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorMessages.forException(l10n, error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return AuthScaffold(
      title: l10n.verifyYourEmail,
      subtitle: widget.email.isEmpty
          ? l10n.verificationCodeSent
          : '${l10n.verificationCodeSent}\n${widget.email}',
      header: Icon(Icons.mark_email_read_outlined, size: 72, color: colors.accent)
          .surfaceEntrance(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = AppSpacing.sm;
              final boxWidth =
                  ((constraints.maxWidth - gap * (_codeLength - 1)) /
                          _codeLength)
                      .clamp(38.0, 56.0);

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_codeLength, (index) {
                  return Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : gap),
                    child: _CodeBox(
                      width: boxWidth,
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      hasError: _errorMessage != null,
                      onChanged: (value) => _onChanged(index, value),
                      onKey: (event) => _onKey(index, event),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),

          Text(
            l10n.sampleCodeHint,
            textAlign: TextAlign.center,
            style: context.text.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),

          AuthErrorBanner(message: _errorMessage),

          AppPrimaryButton(
            label: l10n.verify,
            loading: _submitting,
            onPressed: _complete ? _submit : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextAction(label: l10n.resendCode, onPressed: _resend),
        ],
      ),
    );
  }
}

class _CodeBox extends StatelessWidget {
  final double width;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final KeyEventResult Function(KeyEvent event) onKey;

  const _CodeBox({
    required this.width,
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
    required this.onKey,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filled = controller.text.isNotEmpty;

    return Focus(
      onKeyEvent: (node, event) => onKey(event),
      child: AnimatedContainer(
        duration: AppMotion.duration(context, AppDuration.fast),
        curve: AppCurves.standard,
        width: width,
        height: 56,
        decoration: BoxDecoration(
          color: colors.surfaceRaised.withValues(alpha: filled ? 0.9 : 0.5),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: hasError
                ? colors.danger
                : (filled ? colors.accent : colors.border),
            width: filled || hasError ? 2 : 1,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          // A one-time-code hint lets the platform offer the SMS/email code
          // straight from the keyboard.
          autofillHints: const [AutofillHints.oneTimeCode],
          style: context.text.headlineSmall,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            counterText: '',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}
