import 'dart:async';

import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../domain/navigation/place.dart';
import '../../il8n/app_localizations.dart';
import '../shared/app_sheet.dart';
import '../shared/pressable.dart';

/// The origin and destination the user chose.
class TripSelection {
  final Place origin;
  final Place destination;

  const TripSelection({required this.origin, required this.destination});
}

/// Opens the trip planner and resolves with the chosen pair, or null if the
/// user backed out.
Future<TripSelection?> showTripPlannerSheet(
  BuildContext context, {
  required PlacesRepository repository,
  Place? initialOrigin,
  Place? initialDestination,
}) {
  return showModalBottomSheet<TripSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _TripPlannerSheet(
      repository: repository,
      initialOrigin: initialOrigin,
      initialDestination: initialDestination,
    ),
  );
}

class _TripPlannerSheet extends StatefulWidget {
  final PlacesRepository repository;
  final Place? initialOrigin;
  final Place? initialDestination;

  const _TripPlannerSheet({
    required this.repository,
    this.initialOrigin,
    this.initialDestination,
  });

  @override
  State<_TripPlannerSheet> createState() => _TripPlannerSheetState();
}

enum _Field { origin, destination }

class _TripPlannerSheetState extends State<_TripPlannerSheet> {
  /// Long enough that a fast typist issues one search instead of eight.
  static const Duration _debounce = Duration(milliseconds: 280);

  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final FocusNode _originFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();

  Place? _origin;
  Place? _destination;
  _Field _active = _Field.origin;

  List<Place> _results = const [];
  bool _searching = false;
  Timer? _debounceTimer;

  /// Guards against a slow earlier search overwriting a faster later one.
  int _searchGeneration = 0;

  @override
  void initState() {
    super.initState();
    _origin = widget.initialOrigin;
    _destination = widget.initialDestination;
    _originController.text = _origin?.name ?? '';
    _destinationController.text = _destination?.name ?? '';

    // Focus whichever field is still empty, so the sheet opens ready for the
    // next thing the user has to do.
    _active = _origin == null ? _Field.origin : _Field.destination;
    _search('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _originController.dispose();
    _destinationController.dispose();
    _originFocus.dispose();
    _destinationFocus.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final generation = ++_searchGeneration;
    setState(() => _searching = true);

    final results = await widget.repository.search(query);

    if (!mounted || generation != _searchGeneration) return;
    setState(() {
      _results = results;
      _searching = false;
    });
  }

  void _select(Place place) {
    setState(() {
      if (_active == _Field.origin) {
        _origin = place;
        _originController.text = place.name;
        // Choosing an origin almost always means the destination is next.
        if (_destination == null) {
          _active = _Field.destination;
          _destinationFocus.requestFocus();
        }
      } else {
        _destination = place;
        _destinationController.text = place.name;
      }
    });
    _search('');
  }

  void _swap() {
    setState(() {
      final origin = _origin;
      _origin = _destination;
      _destination = origin;

      final originText = _originController.text;
      _originController.text = _destinationController.text;
      _destinationController.text = originText;
    });
  }

  void _submit() {
    final origin = _origin;
    final destination = _destination;
    if (origin == null || destination == null) return;
    Navigator.of(context).pop(
      TripSelection(origin: origin, destination: destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final ready = _origin != null && _destination != null;

    return AppSheet(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHandle(),

            Text(l10n.planYourTrip, style: context.text.headlineSmall),
            const SizedBox(height: AppSpacing.lg),

            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _PlaceField(
                        controller: _originController,
                        focusNode: _originFocus,
                        label: l10n.originLabel,
                        hint: l10n.chooseOrigin,
                        active: _active == _Field.origin,
                        leading: Icon(
                          Icons.trip_origin,
                          size: 18,
                          color: colors.accent,
                        ),
                        onChanged: _onQueryChanged,
                        onFocused: () {
                          setState(() => _active = _Field.origin);
                          _search(_originController.text);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _PlaceField(
                        controller: _destinationController,
                        focusNode: _destinationFocus,
                        label: l10n.destinationLabel,
                        hint: l10n.chooseDestination,
                        active: _active == _Field.destination,
                        leading: Icon(
                          Icons.place,
                          size: 18,
                          color: colors.danger,
                        ),
                        onChanged: _onQueryChanged,
                        onFocused: () {
                          setState(() => _active = _Field.destination);
                          _search(_destinationController.text);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Pressable(
                  onTap: _swap,
                  semanticLabel: l10n.swapPlaces,
                  child: Icon(Icons.swap_vert, color: colors.textSecondary),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),
            Flexible(child: _results_(context)),
            const SizedBox(height: AppSpacing.lg),

            ElevatedButton.icon(
              onPressed: ready ? _submit : null,
              icon: const Icon(Icons.route, size: 20),
              label: Text(l10n.calculateRoute),
            ),
          ],
        ),
    );
  }

  Widget _results_(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_searching && _results.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      );
    }

    if (_results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Text(
          l10n.noPlacesFound,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium,
        ),
      );
    }

    final selectedId =
        _active == _Field.origin ? _origin?.id : _destination?.id;

    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final place = _results[index];
        return _PlaceTile(
          place: place,
          selected: place.id == selectedId,
          onTap: () => _select(place),
        ).entrance(context, index: index, offsetY: 10);
      },
    );
  }
}

class _PlaceField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final String hint;
  final bool active;
  final Widget leading;
  final ValueChanged<String> onChanged;
  final VoidCallback onFocused;

  const _PlaceField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.active,
    required this.leading,
    required this.onChanged,
    required this.onFocused,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: AppMotion.duration(context, AppDuration.fast),
      curve: AppCurves.standard,
      decoration: BoxDecoration(
        color: colors.surfaceRaised.withValues(alpha: active ? 0.9 : 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: active ? colors.accent : colors.border,
          width: active ? 2 : 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onTap: onFocused,
              textInputAction: TextInputAction.search,
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final Place place;
  final bool selected;
  final VoidCallback onTap;

  const _PlaceTile({
    required this.place,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Pressable(
      onTap: onTap,
      enforceMinTarget: false,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? colors.accent.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.location_on_outlined,
              size: 20,
              color: selected ? colors.accent : colors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyLarge,
                  ),
                  Text(
                    place.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
