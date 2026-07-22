import 'package:flutter/material.dart';

import '../../state/theme_state.dart';

/// The light/dark switch used in the drawer and in Settings.
///
/// The thumb carries the icon for the mode it will switch *to*, so the control
/// confirms the change itself instead of relying on the whole screen
/// recolouring.
class LightDarkWidget extends StatelessWidget {
  const LightDarkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeState.notifier,
      builder: (context, isDark, _) {
        return Switch(
          value: isDark,
          onChanged: ThemeState.setDark,
          thumbIcon: WidgetStateProperty.resolveWith(
            (states) => Icon(
              states.contains(WidgetState.selected)
                  ? Icons.dark_mode
                  : Icons.light_mode,
              size: 16,
            ),
          ),
        );
      },
    );
  }
}
