import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/map_config.dart';
import '../../l10n/generated/app_localizations.dart';
import 'placeholder_map.dart';
import 'provider_map.dart';

/// خريطة حقيقية؛ عند تعذّر إذن الموقع نعرض القاهرة كمنطقة افتراضية
/// من دون الادعاء أن دبوس الموقع هو موقع المستخدم الفعلي.
class LiveMapCard extends StatefulWidget {
  const LiveMapCard({super.key, this.height = 220});
  final double height;

  @override
  State<LiveMapCard> createState() => _LiveMapCardState();
}

class _LiveMapCardState extends State<LiveMapCard> {
  static const LatLng _cairoFallback = LatLng(30.0444, 31.2357);
  final ProviderMapController _controller = ProviderMapController();
  LatLng? _position;
  bool _locating = true;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    if (!mounted) return;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted) setState(() => _locating = false);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _locating = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;

      final point = LatLng(position.latitude, position.longitude);
      setState(() {
        _position = point;
        _locating = false;
      });
      _controller.move(point, 15);
    } catch (error) {
      debugPrint('Current location unavailable: $error');
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!MapConfig.hasMapAccess) {
      return PlaceholderMap(height: widget.height, caption: l10n.mapTokenMissing);
    }

    final center = _position ?? _cairoFallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            ProviderMap(
              controller: _controller,
              center: center,
              zoom: 14,
              showUserLocation: _position != null,
              pins: _position == null
                  ? const <MapPin>[]
                  : [
                      MapPin(
                        point: center,
                        icon: Icons.my_location,
                        color: theme.colorScheme.primary,
                        googleHue: BitmapHue.pickup,
                      ),
                    ],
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
