import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map_config.dart';
import '../../data/map_service.dart';
import '../../data/map_service_factory.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';
import '../shared/provider_map.dart';

/// اختيار الوجهة على خريطة حقيقية: بحث عن مكان أو ضغطة على الخريطة،
/// ثم رسم المسار وحساب المسافة والزمن.
///
/// الخريطة نفسها تأتي من [ProviderMap]، وخدمات البحث والمسار من
/// [MapService]، فيعمل نفس الشاشة مع Mapbox أو Google.
class DestinationPickerScreen extends StatefulWidget {
  const DestinationPickerScreen({
    super.key,
    required this.pickup,
    this.service,
  });

  final Place pickup;
  final MapService? service;

  @override
  State<DestinationPickerScreen> createState() =>
      _DestinationPickerScreenState();
}

class _DestinationPickerScreenState extends State<DestinationPickerScreen> {
  late final MapService _service = widget.service ?? buildMapService();
  final ProviderMapController _mapController = ProviderMapController();
  final TextEditingController _searchController = TextEditingController();

  LatLng? _destination;
  String? _destinationLabel;
  RouteInfo? _route;
  List<PlaceSuggestion> _results = const <PlaceSuggestion>[];
  bool _searching = false;
  bool _routing = false;
  bool _failed = false;

  LatLng get _pickupPoint => LatLng(widget.pickup.lat, widget.pickup.lng);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 3) {
      return;
    }
    setState(() {
      _searching = true;
      _failed = false;
    });
    try {
      final results = await _service.searchPlaces(
        query.trim(),
        near: _pickupPoint,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _results = results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _searching = false;
        _results = const <PlaceSuggestion>[];
        _failed = true;
      });
    }
  }

  Future<void> _select(LatLng point, String? label) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _destination = point;
      _destinationLabel = label ?? l10n.destination;
      _results = const <PlaceSuggestion>[];
      _routing = true;
      _failed = false;
      _route = null;
    });
    _mapController.move(point, 14);

    if (label == null) {
      // ضغطة على الخريطة: نطلب عنوانا مقروءا للنقطة المختارة.
      try {
        final address = await _service.reverseGeocode(point);
        if (mounted && address != null && address.isNotEmpty) {
          setState(() => _destinationLabel = address);
        }
      } catch (_) {
        // الاسم الافتراضي يكفي؛ المسار هو المهم.
      }
    }

    try {
      final route = await _service.route(_pickupPoint, point);
      if (!mounted) {
        return;
      }
      setState(() {
        _route = route;
        _routing = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _routing = false;
        _failed = true;
      });
    }
  }

  void _confirm() {
    final destination = _destination;
    final route = _route;
    if (destination == null || route == null) {
      return;
    }
    Navigator.of(context).pop(
      DestinationSelection(
        destination: Place(
          label: _destinationLabel ?? 'الوجهة',
          lat: destination.latitude,
          lng: destination.longitude,
        ),
        route: route,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!MapConfig.hasMapAccess) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.pickOnMap)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.mapTokenMissing, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final destination = _destination;
    final route = _route;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pickOnMap)),
      body: Stack(
        children: [
          ProviderMap(
            controller: _mapController,
            center: _pickupPoint,
            zoom: 12.5,
            onTap: (point) => _select(point, null),
            route: route,
            pins: [
              MapPin(
                point: _pickupPoint,
                icon: Icons.my_location,
                color: theme.colorScheme.primary,
                googleHue: BitmapHue.pickup,
              ),
              if (destination != null)
                MapPin(
                  point: destination,
                  icon: Icons.place,
                  color: theme.colorScheme.error,
                  googleHue: BitmapHue.destination,
                ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _search,
                      decoration: InputDecoration(
                        hintText: l10n.searchDestination,
                        border: InputBorder.none,
                        icon: const Icon(Icons.search),
                        suffixIcon: _searching
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
                if (_results.isNotEmpty)
                  Card(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final suggestion in _results)
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.place_outlined),
                            title: Text(suggestion.name),
                            subtitle: Text(
                              suggestion.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => _select(
                              suggestion.point,
                              suggestion.name,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_routing)
                      Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 12),
                          Text(l10n.searching),
                        ],
                      )
                    else if (route != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _destinationLabel ?? l10n.destination,
                            style: theme.textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.routeSummary(
                              route.distanceKm.toStringAsFixed(1),
                              route.durationMinutes.toString(),
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      )
                    else
                      Text(
                        _failed ? l10n.routingFailed : l10n.tapMapHint,
                        style: theme.textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: route == null || _routing ? null : _confirm,
                      child: Text(l10n.confirmDestination),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
