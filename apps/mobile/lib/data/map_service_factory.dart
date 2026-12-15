import 'package:http/http.dart' as http;

import '../core/map_config.dart';
import 'google_maps_client.dart';
import 'map_service.dart';
import 'mapbox_client.dart';

/// يختار تنفيذ خدمة الخرائط حسب المزوّد المطلوب وقت البناء.
MapService buildMapService({http.Client? client}) {
  if (MapConfig.isGoogle) {
    return GoogleMapsClient(client: client);
  }
  return MapboxClient(client: client);
}
