import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../design/app_theme.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../../state/theme_state.dart';
import '../../state/user_avatar_state.dart';
import 'app_sheet.dart';
import 'pressable.dart';

/// A tappable avatar that opens the camera or the gallery.
///
/// Both sources are offered rather than jumping straight to the camera: the
/// user may already have the photo they want, and forcing a capture is the
/// faster way to get abandoned at the permission prompt.
class AvatarPicker extends StatelessWidget {
  final double radius;

  const AvatarPicker({super.key, this.radius = 64});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Pressable(
      onTap: () => pickAndSetAvatar(context),
      semanticLabel: l10n.changePhoto,
      enforceMinTarget: false,
      child: ValueListenableBuilder<Uint8List?>(
        valueListenable: UserAvatarState.avatarBytesNotifier,
        builder: (context, bytes, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Crossfading between the placeholder and the picked photo makes
              // the change feel like the same element updating.
              AnimatedSwitcher(
                duration: AppMotion.duration(context, AppDuration.medium),
                child: CircleAvatar(
                  key: ValueKey<bool>(bytes != null),
                  radius: radius,
                  backgroundColor: colors.surfaceRaised,
                  backgroundImage: bytes != null
                      ? MemoryImage(bytes)
                      : AssetImage(themeBackground(context)) as ImageProvider,
                ),
              ),
              if (bytes == null)
                Icon(
                  Icons.add_a_photo_outlined,
                  size: radius * 0.6,
                  color: colors.textPrimary,
                ),
              // A small badge is enough to say "this is editable" once a photo
              // is set, without covering the photo itself.
              if (bytes != null)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.background, width: 2),
                    ),
                    child: Icon(
                      Icons.edit,
                      size: 14,
                      color: colors.onAccent,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Asks for a source, opens it and stores the resulting bytes.
///
/// A cancelled picker and a denied permission both end the same way — nothing
/// changes — so neither is treated as an error worth interrupting the user for.
Future<void> pickAndSetAvatar(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;

  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useSafeArea: true,
    builder: (context) => AppSheet(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.selectFromGallery),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: Text(l10n.takeAPhoto),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.close),
            title: Text(l10n.cancel),
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );

  if (source == null) return;

  try {
    final picked = await ImagePicker().pickImage(
      source: source,
      // Avatars are displayed at ~128dp; anything larger is bytes held in
      // memory for no visible gain.
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 80,
    );
    if (picked == null) return;
    UserAvatarState.avatarBytesNotifier.value = await picked.readAsBytes();
  } catch (_) {
    // Permission denied or no camera available: the avatar simply stays as it
    // was.
  }
}
