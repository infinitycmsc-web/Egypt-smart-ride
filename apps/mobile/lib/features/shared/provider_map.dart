import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';

import '../../core/map_config.dart';
import '../../core/mapbox_config.dart';
import '../../models/route_info.dart';

/// مقبض موحّد لتحريك كاميرا الخريطة أيًّا كان المزوّد.
class ProviderMapController {
  MapController? _mapbox;
  gmaps.GoogleMapController? _google;

  void attachMapbox(MapController controller) => _mapbox = controller;

  void attachGoogle(gmaps.GoogleMapController controller) => _google = controller;

  void move(LatLng point, double zoom) {
    _mapbox?.move(point, zoom);
    _google?.animateCamera(
      gmaps.CameraUpdate.newLatLngZoom(
        gmaps.LatLng(point.latitude, point.longitude),
        zoom,
      ),
    );
  }
}

/// ألوان دبابيس Google (hue) المستخدمة في الشاشات.
class BitmapHue {
  const BitmapHue._();

  static const double pickup = 210;
  static const double destination = 0;
}

/// علامة على الخريطة. شكلها يختلف بين المزوّدين: أيقونة في Mapbox،
/// ودبوس ملوّن في Google (لا يقبل Google أيقونات مرسومة بالكود).
class MapPin {
  const MapPin({
    required this.point,
    required this.icon,
    required this.color,
    this.googleHue = 210,
  });

  final LatLng point;
  final IconData icon;
  final Color color;
  final double googleHue;
}

/// خريطة واحدة تخدم المزوّدين: Mapbox (بلاطات نقطية داخل FlutterMap)
/// أو Google (google_maps_flutter). الشاشات ترسم هذه الودجت فقط.
class ProviderMap extends StatefulWidget {
  const ProviderMap({
    super.key,
    required this.controller,
    required this.center,
    required this.zoom,
    this.pins = const <MapPin>[],
    this.route,
    this.onTap,
    this.showUserLocation = false,
    this.showAttribution = true,
  });

  final ProviderMapController controller;
  final LatLng center;
  final double zoom;
  final List<MapPin> pins;
  final RouteInfo? route;
  final ValueChanged<LatLng>? onTap;
  final bool showUserLocation;
  final bool showAttribution;

  @override
  State<ProviderMap> createState() => _ProviderMapState();
}

class _ProviderMapState extends State<ProviderMap> {
  final MapController _mapboxController = MapController();

  @override
  void initState() {
    super.initState();
    widget.controller.attachMapbox(_mapboxController);
  }

  @override
  void dispose() {
    _mapboxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final map = MapConfig.isGoogle ? _buildGoogle(theme) : _buildMapbox(theme);

    if (!MapConfig.isMapbox || !widget.showAttribution) {
      return map;
    }
    return Stack(
      children: [
        map,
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
      ],
    );
  }

  Widget _buildMapbox(ThemeData theme) {
    return FlutterMap(
      mapController: _mapboxController,
      options: MapOptions(
        initialCenter: widget.center,
        initialZoom: widget.zoom,
        onTap: widget.onTap == null ? null : (_, point) => widget.onTap!(point),
      ),
      children: [
        TileLayer(
          urlTemplate: MapboxConfig.rasterTiles(),
          maxZoom: 19,
          userAgentPackageName: 'com.smartride.eg.rider',
        ),
        if (widget.route != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: widget.route!.points,
                strokeWidth: 5,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final pin in widget.pins)
              Marker(
                point: pin.point,
                width: 44,
                height: 44,
                child: Icon(pin.icon, size: 28, color: pin.color),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoogle(ThemeData theme) {
    return gmaps.GoogleMap(
      initialCameraPosition: gmaps.CameraPosition(
        target: _toGoogle(widget.center),
        zoom: widget.zoom,
      ),
      onMapCreated: widget.controller.attachGoogle,
      onTap: widget.onTap == null
          ? null
          : (point) => widget.onTap!(_fromGoogle(point)),
      myLocationEnabled: widget.showUserLocation,
      myLocationButtonEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      zoomControlsEnabled: false,
      markers: {
        for (final pin in widget.pins)
          gmaps.Marker(
            markerId: gmaps.MarkerId(
              '${pin.point.latitude},${pin.point.longitude},${pin.googleHue}',
            ),
            position: _toGoogle(pin.point),
            icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(pin.googleHue),
          ),
      },
      polylines: widget.route == null
          ? const <gmaps.Polyline>{}
          : {
              gmaps.Polyline(
                polylineId: const gmaps.PolylineId('route'),
                points: widget.route!.points.map(_toGoogle).toList(),
                width: 5,
                color: theme.colorScheme.primary,
              ),
            },
    );
  }

  static gmaps.LatLng _toGoogle(LatLng point) =>
      gmaps.LatLng(point.latitude, point.longitude);

  static LatLng _fromGoogle(gmaps.LatLng point) =>
      LatLng(point.latitude, point.longitude);
}
