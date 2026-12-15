import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/mapbox_config.dart';
import '../../l10n/generated/app_localizations.dart';
import 'placeholder_map.dart';

/// خريطة حقيقية تعرض موقع المستخدم الحالي، وتتراجع إلى وسط القاهرة
/// إذا لم يُسمح بالوصول إلى الموقع.
class LiveMapCard extends StatefulWidget {
  const LiveMapCard({super.key, this.height = 220});

  final double height;

  @override
  State<LiveMapCard> createState() => _LiveMapCardState();
}

class _LiveMapCardState extends State<LiveMapCard> {
  static const LatLng _cairoFallback = LatLng(30.0444, 31.2357);

  final MapController _controller = MapController();
  LatLng? _position;
  bool _locating = true;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    if (!mounted) {
      return;
    }
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() => _locating = false);
        }
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() => _locating = false);
        }
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) {
        return;
      }
      final point = LatLng(position.latitude, position.longitude);
      setState(() {
        _position = point;
        _locating = false;
      });
      _controller.move(point, 15);
    } catch (_) {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!MapboxConfig.hasToken) {
      return PlaceholderMap(height: widget.height, caption: l10n.mapTokenMissing);
    }

    final center = _position ?? _cairoFallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(initialCenter: center, initialZoom: 14),
              children: [
                TileLayer(
                  urlTemplate: MapboxConfig.rasterTiles(),
                  userAgentPackageName: 'com.smartride.eg.rider',
                  maxZoom: 19,
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: center,
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.my_location,
                        size: 28,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 8,
              bottom: 8,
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
              right: 8,
              bottom: 8,
              child: FloatingActionButton.small(
                heroTag: 'locate-${widget.hashCode}',
                onPressed: _locating ? null : _locate,
                child: _locating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
