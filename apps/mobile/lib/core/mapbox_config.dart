/// إعدادات الخريطة. المفتاح يُمرَّر وقت البناء ولا يُحفظ في المستودع.
class MapboxConfig {
  const MapboxConfig._();

  static const String token = String.fromEnvironment('MAPBOX_TOKEN');

  static bool get hasToken => token.isNotEmpty;

  /// قالب بلاطات Mapbox بصيغة نقطية، يعمل مع أي مزود خرائط في الواجهة.
  static String rasterTiles({String style = 'streets-v12'}) =>
      'https://api.mapbox.com/styles/v1/mapbox/$style/tiles/512/{z}/{x}/{y}@2x'
      '?access_token=$token';
}
