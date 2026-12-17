import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/domain/geo.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/location/location_service.dart';

/// FR-28 / ADR-038: the branch's map pin, taken from the device while the
/// owner stands at the venue. No map tiles yet (no map package); the pin is
/// shown as coordinates and can be cleared.
class LocationPin extends ConsumerStatefulWidget {
  const LocationPin({super.key, required this.pin, required this.onChanged});

  final GeoPoint? pin;
  final ValueChanged<GeoPoint?> onChanged;

  @override
  ConsumerState<LocationPin> createState() => _LocationPinState();
}

class _LocationPinState extends ConsumerState<LocationPin> {
  bool _locating = false;

  Future<void> _useCurrent() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _locating = true);
    final here = await ref.read(locationServiceProvider).current();
    if (!mounted) return;
    setState(() => _locating = false);
    if (here == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.locationUnavailablePin)));
      return;
    }
    widget.onChanged(here);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pin = widget.pin;
    return Container(
      key: const Key('location.pin'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tones.infoSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tones.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: pin == null ? theme.colorScheme.surface : theme.colorScheme.primary,
                child: Icon(Icons.location_on, color: pin == null ? theme.colorScheme.outline : theme.colorScheme.onPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pin == null ? l10n.noPinYet : l10n.pinnedLabel, style: theme.textTheme.titleSmall),
                    Text(
                      pin == null
                          ? l10n.pinHelp
                          : '${pin.lat.toStringAsFixed(5)}, ${pin.lng.toStringAsFixed(5)}',
                      key: const Key('location.coords'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (pin != null)
                IconButton(
                  key: const Key('location.clear'),
                  tooltip: l10n.clearPin,
                  icon: const Icon(Icons.close),
                  onPressed: () => widget.onChanged(null),
                ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('location.useCurrent'),
            icon: _locating
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location, size: 18),
            label: Text(l10n.useCurrentLocation),
            onPressed: _locating ? null : _useCurrent,
          ),
        ],
      ),
    );
  }
}
