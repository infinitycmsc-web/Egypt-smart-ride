import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../data/current_location.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/repositories.dart';
import '../../data/tariff_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/parcel.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';
import '../../models/trip_quote.dart';
import '../../core/design_system.dart';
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

  /// نوع الخدمة: رحلة راكب أو توصيل طرد.
  String _service = 'ride';
  final TariffService _tariff = TariffService();
  final _recipientName = TextEditingController();
  final _recipientPhone = TextEditingController();
  final _parcelNotes = TextEditingController();
  ParcelKind _parcelKind = ParcelKind.box;
  ParcelSize _parcelSize = ParcelSize.small;
  String _deliveryCode = '';
  String? _parcelError;

  bool get _isParcel => _service == 'parcel';

  String get _languageCode => Localizations.localeOf(context).languageCode;

  @override
  void dispose() {
    _recipientName.dispose();
    _recipientPhone.dispose();
    _parcelNotes.dispose();
    super.dispose();
  }

  DestinationSelection? _selection;
  TripQuote? _quote;
  bool _loading = false;
  bool _submitting = false;

  /// اختيار نقطة الانطلاق من الخريطة (لمس أو سحب الدبوس أو بحث).
  Future<void> _pickPickup() async {
    final selection = await Navigator.of(context).push<DestinationSelection>(
      MaterialPageRoute<DestinationSelection>(
        builder: (_) => DestinationPickerScreen(
          pickup: _pickup,
          forPickup: true,
        ),
      ),
    );
    if (selection == null || !mounted) {
      return;
    }
    setState(() {
      _pickup = selection.destination;
      // المسار القديم بقى غلط بعد ما النقطة اتغيرت.
      _selection = null;
      _quote = null;
      _parcelError = null;
    });
  }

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
    final quote = _isParcel
        ? await _tariff.quoteParcel(
            distanceKm: selection.route.distanceKm,
            durationMinutes: selection.route.durationMinutes,
          )
        : await rideRepository.quote(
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
    if (_isParcel) {
      if (_recipientName.text.trim().isEmpty ||
          _recipientPhone.text.trim().isEmpty) {
        setState(() => _parcelError = _languageCode == 'ar'
            ? 'اكتب اسم المستلم ورقم تليفونه.'
            : 'Add the recipient name and phone.');
        return;
      }
    }
    setState(() {
      _submitting = true;
      _parcelError = null;
    });
    if (_isParcel && _deliveryCode.isEmpty) {
      // ٦ أرقام بدل ٤: الكود بيتحقق منه على السيرفر، و٦ أرقام تصعّب التخمين.
      _deliveryCode = (100000 + DateTime.now().millisecondsSinceEpoch % 900000)
          .toString();
    }
    final parcel = _isParcel
        ? ParcelDetails(
            kind: _parcelKind,
            size: _parcelSize,
            recipientName: _recipientName.text.trim(),
            recipientPhone: _recipientPhone.text.trim(),
            notes: _parcelNotes.text.trim(),
          )
        : null;
    final ride = await rideRepository.requestRide(
      pickup: _pickup,
      dropoff: selection.destination,
      quote: quote,
      service: _service,
      parcel: parcel?.toMap(),
      deliveryCode: _isParcel ? _deliveryCode : null,
    );
    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);
    if (_isParcel) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(_languageCode == 'ar' ? 'كود التسليم' : 'Delivery code'),
          content: Text(
            _languageCode == 'ar'
                ? 'الكود $_deliveryCode — ابعته للمستلم، والسائق هيطلبه منه وقت التسليم.'
                : 'Code $_deliveryCode - send it to the recipient; the driver asks for it at drop-off.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_languageCode == 'ar' ? 'تمام' : 'OK'),
            ),
          ],
        ),
      );
    }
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
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 220,
              child: ProviderMap(
                controller: _mapController,
                center: pointOf(_pickup),
                zoom: selection == null ? 15 : 13,
                route: selection?.route,
                onTap: (_) => _pickDestination(),
                showUserLocation: true,
                pins: [
                  MapPin(
                    point: pointOf(_pickup),
                    icon: Icons.my_location,
                    color: theme.colorScheme.primary,
                    googleHue: BitmapHue.pickup,
                  ),
                  if (selection != null)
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
          SegmentedButton<String>(
            segments: [
              ButtonSegment<String>(
                value: 'ride',
                icon: const Icon(Icons.person_pin_circle_outlined),
                label: Text(_languageCode == 'ar' ? 'راكب' : 'Ride'),
              ),
              ButtonSegment<String>(
                value: 'parcel',
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(_languageCode == 'ar' ? 'طرد' : 'Parcel'),
              ),
            ],
            selected: {_service},
            onSelectionChanged: (values) => setState(() {
              _service = values.first;
              _quote = null;
              _selection = null;
              _parcelError = null;
            }),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(_isParcel
                      ? Icons.inventory_2_outlined
                      : Icons.my_location),
                  title: Text(l10n.pickup),
                  subtitle: Text(_pickup.label),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: _pickPickup,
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
          if (_isParcel) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _languageCode == 'ar' ? 'تفاصيل الطرد' : 'Parcel details',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final kind in ParcelKind.values)
                          ChoiceChip(
                            label: Text(kind.label(_languageCode)),
                            selected: _parcelKind == kind,
                            onSelected: (_) =>
                                setState(() => _parcelKind = kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final size in ParcelSize.values)
                          ChoiceChip(
                            label: Text(size.label(_languageCode)),
                            selected: _parcelSize == size,
                            onSelected: (_) =>
                                setState(() => _parcelSize = size),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _recipientName,
                      decoration: InputDecoration(
                        labelText: _languageCode == 'ar'
                            ? 'اسم المستلم'
                            : 'Recipient name',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _recipientPhone,
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: _languageCode == 'ar'
                            ? 'رقم تليفون المستلم'
                            : 'Recipient phone',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _parcelNotes,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: _languageCode == 'ar'
                            ? 'ملاحظات للسائق (اختياري)'
                            : 'Notes for the driver (optional)',
                      ),
                    ),
                    if (_parcelError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _parcelError!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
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
