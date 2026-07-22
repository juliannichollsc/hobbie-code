import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';

/// A labelled text field.
///
/// The label is a real, always-visible label rather than a placeholder, errors
/// appear directly under the field they belong to, and validation runs on blur
/// instead of on every keystroke so the user is not corrected mid-typing.
class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final String? helper;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  /// Enables the platform's autofill for this field (email, password, ...).
  final List<String>? autofillHints;

  final bool obscurable;
  final bool required;
  final Widget? prefix;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.helper,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscurable = false,
    this.required = false,
    this.prefix,
    this.validator,
    this.onSubmitted,
    this.focusNode,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _ownsFocusNode = false;
  bool _obscured = true;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  /// Losing focus is what marks the field as "the user is done here", which is
  /// when showing an error becomes helpful rather than nagging.
  void _onFocusChanged() {
    if (!_focusNode.hasFocus && !_touched) {
      setState(() => _touched = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xs),
          child: Row(
            children: [
              Text(widget.label, style: context.text.titleSmall),
              if (widget.required)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: Text(
                    '*',
                    style: context.text.titleSmall?.copyWith(color: colors.danger),
                  ),
                ),
            ],
          ),
        ),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          obscureText: widget.obscurable && _obscured,
          style: context.text.bodyLarge,
          validator: widget.validator,
          autovalidateMode: _touched
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          onFieldSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            hintText: widget.hint,
            helperText: widget.helper,
            prefixIcon: widget.prefix,
            suffixIcon: widget.obscurable
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    tooltip: _obscured ? 'Show' : 'Hide',
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// The primary call to action.
///
/// While [loading] is true the button is inert and swaps its label for a
/// spinner, so a slow request can never be submitted twice.
class AppPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  const AppPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppDuration.fast),
        child: loading
            ? SizedBox(
                key: const ValueKey('loading'),
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: colors.textMuted,
                ),
              )
            : Row(
                key: const ValueKey('label'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}

/// A low-emphasis inline action, e.g. "Already have an account? Log in".
class AppTextAction extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const AppTextAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: onPressed, child: Text(label));
  }
}
