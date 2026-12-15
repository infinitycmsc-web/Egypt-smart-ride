import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../data/current_location.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/repositories.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';
import '../../models/trip_quote.dart';
import '../../core/design_system.dart';
import '../shared/placeholder_map.dart';
import '../shared/provider_map.dart';
import 'destination_picker_screen.dart';
import 'negotiation_sheet.dart';
import 'rider_live_tracking_screen.dart';
import 'rider_tracking_screen.dart';

/// شاشة طلب الرحلة: نقطة الانطلاق، ثم الوجهة من الخريطة، ثم عرض السعر.
class RiderRequestScreen extends StatefulWidget {
  const RiderRequestScreen({super.key});

  @override
  State<RiderRequestScreen> createState() => _RiderRequestScreenState();
}

class _RiderRequestScreenState extends State<RiderRequestScreen> {
  /// نقطة الانطلاق: موقع المستخدم الحالي، ووسط القاهرة إن لم يُسمح به.
  Place _pickup = cairoCenter;

  final ProviderMapController _mapController = ProviderMapController();

  @override
  void initState() {
    super.initState();
    _loadPickup();
  }

  Future<void> _loadPickup() async {
    final place = await currentPlace();
    if (!mounted || place == null) {
      return;
    }
    setState(() => _pickup = place);
  }

  bool _negotiate = false;

  DestinationSelection? _selection;
  TripQuote? _quote;
  bool _loading = false;
  bool _submitting = false;

  Future<void> _pickDestination() async {
    final selection = await Navigator.of(context).push<DestinationSelection>(
      MaterialPageRoute<DestinationSelection>(
        builder: (_) => DestinationPickerScreen(pickup: _pickup),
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
      MaterialPageRoute<void>(
        builder: (_) => FirebaseBootstrap.ready
            ? RiderLiveTrackingScreen(rideId: ride.id)
            : RiderTrackingScreen(ride: ride),
      ),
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
          if (selection == null)
            PlaceholderMap(height: 160, caption: l10n.mapRoute)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 200,
                child: ProviderMap(
                  controller: _mapController,
                  center: pointOf(_pickup),
                  zoom: 13,
                  route: selection.route,
                  pins: [
                    MapPin(
                      point: pointOf(_pickup),
                      icon: Icons.my_location,
                      color: theme.colorScheme.primary,
                      googleHue: BitmapHue.pickup,
                    ),
                    MapPin(
                      point: pointOf(selection.destination),
                      icon: Icons.place,
                      color: theme.colorScheme.error,
                      googleHue: BitmapHue.destination,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: Text(l10n.pickup),
                  subtitle: Text(_pickup.label),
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.estimatedFare,
                            style: theme.textTheme.titleMedium),
                        Row(
                          children: [
                            const Icon(
                              Icons.directions_car_filled,
                              size: 22,
                              color: AppColors.navy,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Money.formatEgp(quote.fareEgp),
                              style: AppType.fare.copyWith(
                                color: AppColors.navy,
                                fontSize: 28,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.routeSummary(
                      quote.distanceKm.toStringAsFixed(1),
                      quote.durationMinutes.toString(),
                    )),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text(l10n.fareModeFixed),
                            selected: !_negotiate,
                            onSelected: (_) => setState(() => _negotiate = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: Text(l10n.fareModeNegotiate),
                            selected: _negotiate,
                            onSelected: (_) => setState(() => _negotiate = true),
                          ),
                        ),
                      ],
                    ),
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
          else if (_negotiate && quote != null)
            FilledButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: false,
                builder: (_) => NegotiationSheet(quote: quote),
              ),
              child: Text(l10n.fareModeNegotiate),
            )
          else
            FilledButton(
              onPressed: quote == null || _submitting ? null : _confirm,
              child: Text(_submitting ? l10n.sending : l10n.requestRideCta),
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
