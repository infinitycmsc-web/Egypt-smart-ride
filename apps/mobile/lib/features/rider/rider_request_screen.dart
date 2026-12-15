import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../data/repositories.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';
import '../../models/trip_quote.dart';
import '../shared/placeholder_map.dart';
import 'destination_picker_screen.dart';
import 'rider_tracking_screen.dart';

/// شاشة طلب الرحلة: نقطة الانطلاق، ثم الوجهة من الخريطة، ثم عرض السعر.
class RiderRequestScreen extends StatefulWidget {
  const RiderRequestScreen({super.key});

  @override
  State<RiderRequestScreen> createState() => _RiderRequestScreenState();
}

class _RiderRequestScreenState extends State<RiderRequestScreen> {
  /// نقطة انطلاق تجريبية في القاهرة حتى نضيف تحديد الموقع الحقيقي.
  static const Place _pickup = Place(
    label: 'نقطة الانطلاق',
    lat: 30.0444,
    lng: 31.2357,
  );

  DestinationSelection? _selection;
  TripQuote? _quote;
  bool _loading = false;
  bool _submitting = false;

  Future<void> _pickDestination() async {
    final selection = await Navigator.of(context).push<DestinationSelection>(
      MaterialPageRoute<DestinationSelection>(
        builder: (_) => const DestinationPickerScreen(pickup: _pickup),
      ),
    );
    if (selection == null || !mounted) {
      return;
    }
    setState(() {
      _selection = selection;
      _quote = null;
      _loading = true;
    });
    final quote = await rideRepository.quote(
      pickup: _pickup,
      dropoff: selection.destination,
      distanceKm: selection.route.distanceKm,
      durationMinutes: selection.route.durationMinutes,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _quote = quote;
      _loading = false;
    });
  }

  Future<void> _confirm() async {
    final quote = _quote;
    final selection = _selection;
    if (quote == null || selection == null || _submitting) {
      return;
    }
    setState(() => _submitting = true);
    final ride = await rideRepository.requestRide(
      pickup: _pickup,
      dropoff: selection.destination,
      quote: quote,
    );
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RiderTrackingScreen(ride: ride)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final quote = _quote;
    final selection = _selection;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PlaceholderMap(height: 160, caption: l10n.mapRoute),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: Text(l10n.pickup),
                  subtitle: Text(l10n.pickupDemo),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(l10n.destination),
                  subtitle: Text(
                    selection?.destination.label ?? l10n.tapMapHint,
                  ),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: _pickDestination,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (quote != null && selection != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.estimatedFare,
                            style: theme.textTheme.titleMedium),
                        Text(
                          Money.formatEgp(quote.fareEgp),
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.routeSummary(
                      quote.distanceKm.toStringAsFixed(1),
                      quote.durationMinutes.toString(),
                    )),
                    const SizedBox(height: 8),
                    Text(l10n.pricingFixed, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          if (selection == null)
            FilledButton.icon(
              onPressed: _pickDestination,
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.pickOnMap),
            )
          else
            FilledButton(
              onPressed: quote == null || _submitting ? null : _confirm,
              child: Text(_submitting ? l10n.sending : l10n.confirmRide),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.cashNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
