import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map_config.dart';
import '../../data/map_service.dart';
import '../../data/map_service_factory.dart';
import '../../data/place_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/place.dart';
import '../../models/route_info.dart';
import '../shared/provider_map.dart';

/// اختيار الوجهة على طريقة تطبيقات النقل: لوحة سفلية للبحث والأماكن
/// الأخيرة، ودبوس في منتصف الخريطة يُحرَّك لاختيار أي نقطة.
class DestinationPickerScreen extends StatefulWidget {
  const DestinationPickerScreen({
    super.key,
    required this.pickup,
    this.forPickup = false,
    this.service,
    this.store,
  });

  final Place pickup;

  /// اختيار نقطة الانطلاق بدل الوجهة: مافيش مسار ولا سعر، النتيجة مكان بس.
  final bool forPickup;
  final MapService? service;
  final PlaceStore? store;

  @override
  State<DestinationPickerScreen> createState() =>
      _DestinationPickerScreenState();
}

class _DestinationPickerScreenState extends State<DestinationPickerScreen> {
  late final MapService _service = widget.service ?? buildMapService();
  late final PlaceStore _store = widget.store ?? PlaceStore();
  final ProviderMapController _mapController = ProviderMapController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  Timer? _geoTimer;

  Place? _selected;
  RouteInfo? _route;
  List<PlaceSuggestion> _suggestions = const <PlaceSuggestion>[];
  List<Place> _recent = const <Place>[];
  Place? _home;
  Place? _work;

  LatLng? _pinPoint;
  String? _pinAddress;
  bool _pinMode = false;

  bool _searching = false;
  bool _routing = false;
  bool _failed = false;

  /// عند اختيار المكان لأول مرة من شريحة المنزل أو العمل.
  String? _savingAs;

  LatLng get _pickupPoint => LatLng(widget.pickup.lat, widget.pickup.lng);

  @override
  void initState() {
    super.initState();
    // اختيار الانطلاق يبدأ بالدبوس على الخريطة، والوجهة تبدأ بالبحث
    // والأماكن الأخيرة، وأي لمسة على الخريطة بتحوّل للدبوس في الحالتين.
    _pinMode = widget.forPickup;
    _loadStoredPlaces();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _geoTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStoredPlaces() async {
    final recent = await _store.recent();
    final home = await _store.savedHome();
    final work = await _store.savedWork();
    if (!mounted) {
      return;
    }
    setState(() {
      _recent = recent;
      _home = home;
      _work = work;
    });
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 3) {
      setState(() {
        _suggestions = const <PlaceSuggestion>[];
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _search(value.trim());
    });
  }

  Future<void> _search(String query) async {
    setState(() {
      _searching = true;
      _failed = false;
    });
    try {
      final results = await _service.searchPlaces(
        query,
        near: _pickupPoint,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _suggestions = results;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _searching = false;
        _suggestions = const <PlaceSuggestion>[];
        _failed = true;
      });
    }
  }

  Future<void> _choosePlace(Place place) async {
    setState(() {
      _selected = place;
      _suggestions = const <PlaceSuggestion>[];
      _pinMode = false;
      _pinPoint = null;
      _pinAddress = null;
      _routing = true;
      _failed = false;
      _route = null;
    });
    _searchController.text = place.label;
    _mapController.move(LatLng(place.lat, place.lng), 15);
    if (widget.forPickup) {
      if (!mounted) {
        return;
      }
      setState(() {
        _pinPoint = LatLng(place.lat, place.lng);
        _pinAddress = place.label;
        _routing = false;
      });
      return;
    }
    try {
      final route = await _service.route(
        _pickupPoint,
        LatLng(place.lat, place.lng),
      );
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

  /// أي لمسة على الخريطة: نقرّب على النقطة ونحددها بالدبوس.
  void _onMapTap(LatLng point) {
    setState(() {
      _pinMode = true;
      _selected = null;
      _suggestions = const <PlaceSuggestion>[];
    });
    _mapController.move(point, 16);
    _onCameraIdle(point);
  }

  /// سحب الخريطة بيبعت أحداث كتير، فبنستنى يهدى قبل ما نسأل عن العنوان.
  void _onCameraIdle(LatLng center) {
    _geoTimer?.cancel();
    _geoTimer = Timer(const Duration(milliseconds: 400), () {
      _resolvePoint(center);
    });
  }

  Future<void> _resolvePoint(LatLng center) async {
    if (!mounted || !_pinMode) {
      return;
    }
    setState(() {
      _pinPoint = center;
      _pinAddress = null;
      _route = null;
      _routing = true;
      _failed = false;
    });
    try {
      final address = await _service.reverseGeocode(center);
      final route =
          widget.forPickup ? null : await _service.route(_pickupPoint, center);
      if (!mounted) {
        return;
      }
      setState(() {
        _pinAddress = address;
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

  void _startPinMode({String? savingAs}) {
    setState(() {
      _pinMode = true;
      _selected = null;
      _route = null;
      _suggestions = const <PlaceSuggestion>[];
      _savingAs = savingAs;
      _pinPoint = null;
      _pinAddress = null;
    });
    _searchController.clear();
  }

  void _clearSelection() {
    setState(() {
      _selected = null;
      _route = null;
      _pinMode = false;
      _pinPoint = null;
      _pinAddress = null;
      _savingAs = null;
    });
    _searchController.clear();
  }

  Future<void> _confirm() async {
    final route = _route;
    if (!widget.forPickup && route == null) {
      return;
    }
    final label = _selected?.label ??
        _pinAddress ??
        (widget.forPickup ? 'نقطة الانطلاق' : 'الوجهة');
    final point = _selected != null
        ? LatLng(_selected!.lat, _selected!.lng)
        : _pinPoint;
    if (point == null) {
      return;
    }
    final place = Place(
      label: label,
      lat: point.latitude,
      lng: point.longitude,
    );
    await _store.remember(place);
    if (_savingAs == 'home') {
      await _store.saveHome(place);
    } else if (_savingAs == 'work') {
      await _store.saveWork(place);
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(
      DestinationSelection(
        destination: place,
        route: route ??
            const RouteInfo(
              points: <LatLng>[],
              distanceKm: 0,
              durationMinutes: 0,
            ),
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

    final showPin = _pinMode && _selected == null;

    return Scaffold(
      body: Stack(
        children: [
          ProviderMap(
            controller: _mapController,
            center: _pickupPoint,
            zoom: 13,
            onTap: _onMapTap,
            onCameraIdle: _onCameraIdle,
            route: _route,
            centerPin: showPin
                ? Icon(
                    Icons.place,
                    size: 44,
                    color: theme.colorScheme.error,
                    shadows: const [
                      Shadow(color: Colors.black26, blurRadius: 6),
                    ],
                  )
                : null,
            pins: [
              if (!showPin)
                MapPin(
                  point: _pickupPoint,
                  icon: Icons.my_location,
                  color: theme.colorScheme.primary,
                  googleHue: BitmapHue.pickup,
                ),
              if (!showPin && _selected != null)
                MapPin(
                  point: LatLng(_selected!.lat, _selected!.lng),
                  icon: Icons.place,
                  color: theme.colorScheme.error,
                  googleHue: BitmapHue.destination,
                ),
            ],
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Material(
                  color: theme.colorScheme.surface,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildSheet(context, l10n, theme),
          ),
        ],
      ),
    );
  }

  Widget _buildSheet(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final hasSelection =
        _selected != null && (_route != null || widget.forPickup);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (value) {
                if (value.trim().length >= 3) {
                  _search(value.trim());
                }
              },
              decoration: InputDecoration(
                hintText: l10n.whereTo,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: IconButton(
                  icon: Icon(
                    hasSelection || _pinMode ? Icons.arrow_back : Icons.search,
                  ),
                  onPressed: hasSelection || _pinMode ? _clearSelection : null,
                ),
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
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
            else if (hasSelection) ...[
              Text(
                _selected!.label,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (_route != null) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.routeSummary(
                    _route!.distanceKm.toStringAsFixed(1),
                    _route!.durationMinutes.toString(),
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _confirm,
                child: Text(widget.forPickup
                    ? l10n.useThisAddress
                    : l10n.confirmDestination),
              ),
            ] else if (_pinMode) ...[
              Text(
                _pinAddress ?? l10n.moveMapHint,
                style: theme.textTheme.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (_route != null)
                Text(
                  l10n.routeSummary(
                    _route!.distanceKm.toStringAsFixed(1),
                    _route!.durationMinutes.toString(),
                  ),
                  style: theme.textTheme.bodyMedium,
                )
              else
                Text(
                  _failed ? l10n.routingFailed : l10n.moveMapHint,
                  style: theme.textTheme.bodySmall,
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: (_pinPoint == null ||
                        (!widget.forPickup && _route == null))
                    ? null
                    : _confirm,
                child: Text(l10n.useThisAddress),
              ),
            ] else if (_suggestions.isNotEmpty)
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = _suggestions[index];
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.place_outlined,
                          size: 20,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      title: Text(
                        suggestion.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        suggestion.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _choosePlace(
                        Place(
                          label: suggestion.name,
                          lat: suggestion.point.latitude,
                          lng: suggestion.point.longitude,
                        ),
                      ),
                    );
                  },
                ),
              )
            else ...[
              if (_failed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.routingFailed,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: _savedChip(
                      theme,
                      icon: Icons.home_outlined,
                      label: l10n.shortcutHome,
                      place: _home,
                      key: 'home',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _savedChip(
                      theme,
                      icon: Icons.work_outline,
                      label: l10n.shortcutWork,
                      place: _work,
                      key: 'work',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.recentPlaces,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 4),
              if (_recent.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.noRecentPlaces,
                    style: theme.textTheme.bodySmall,
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _recent.length,
                    itemBuilder: (context, index) {
                      final place = _recent[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.history, size: 20),
                        title: Text(
                          place.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _choosePlace(place),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _savedChip(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required Place? place,
    required String key,
  }) {
    return OutlinedButton.icon(
      onPressed: () {
        if (place != null) {
          _choosePlace(place);
          return;
        }
        _startPinMode(savingAs: key);
      },
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
      ),
    );
  }
}
