import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/mapbox_config.dart';
import '../../data/mapbox_client.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';

/// اختيار الوجهة على خريطة حقيقية: بحث عن مكان أو ضغطة على الخريطة،
/// ثم رسم المسار وحساب المسافة والزمن.
class DestinationPickerScreen extends StatefulWidget {
  const DestinationPickerScreen({
    super.key,
    required this.pickup,
    this.client,
  });

  final Place pickup;
  final MapboxClient? client;

  @override
  State<DestinationPickerScreen> createState() =>
      _DestinationPickerScreenState();
}

class _DestinationPickerScreenState extends State<DestinationPickerScreen> {
  late final MapboxClient _client = widget.client ?? MapboxClient();
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  LatLng? _destination;
  String? _destinationLabel;
  RouteInfo? _route;
  List<PlaceSuggestion> _results = const <PlaceSuggestion>[];
  bool _searching = false;
  bool _routing = false;
  bool _failed = false;

  LatLng get _pickupPoint =>
      LatLng(widget.pickup.lat, widget.pickup.lng);

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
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
      final results =
          await _client.searchPlaces(query.trim(), near: _pickupPoint);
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

  Future<void> _select(LatLng point, String label) async {
    setState(() {
      _destination = point;
      _destinationLabel = label;
      _results = const <PlaceSuggestion>[];
      _routing = true;
      _failed = false;
      _route = null;
    });
    _mapController.move(point, 14);
    try {
      final route = await _client.route(_pickupPoint, point);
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

    if (!MapboxConfig.hasToken) {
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
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pickupPoint,
              initialZoom: 12.5,
              onTap: (tapPosition, point) =>
                  _select(point, l10n.destination),
            ),
            children: [
              TileLayer(
                urlTemplate: MapboxConfig.rasterTiles(),
                tileDimension: 512,
                zoomOffset: -1,
                maxZoom: 19,
                userAgentPackageName: 'com.smartride.eg.rider',
              ),
              if (route != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: route.points,
                      strokeWidth: 5,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _pickupPoint,
                    width: 40,
                    height: 40,
                    child: Icon(Icons.my_location,
                        color: theme.colorScheme.primary),
                  ),
                  if (destination != null)
                    Marker(
                      point: destination,
                      width: 40,
                      height: 40,
                      child: Icon(Icons.place, color: theme.colorScheme.error),
                    ),
                ],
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
            bottom: 150,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: Colors.white70,
              child: const Text(
                '© Mapbox © OpenStreetMap',
                style: TextStyle(fontSize: 10, color: Colors.black87),
              ),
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
                      Text(
                        l10n.routeSummary(
                          route.distanceKm.toStringAsFixed(1),
                          route.durationMinutes.toString(),
                        ),
                        style: theme.textTheme.titleMedium,
                      )
                    else
                      Text(
                        _failed ? l10n.routingFailed : l10n.tapMapHint,
                        style: theme.textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed:
                          route == null || _routing ? null : _confirm,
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
