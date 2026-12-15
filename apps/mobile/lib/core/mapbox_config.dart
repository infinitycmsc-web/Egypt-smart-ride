/// إعدادات الخريطة. المفتاح يُمرَّر وقت البناء ولا يُحفظ في المستودع.
class MapboxConfig {
  const MapboxConfig._();

  static const String token = String.fromEnvironment('MAPBOX_TOKEN');

  static bool get hasToken => token.isNotEmpty;

  /// بلاطات Mapbox النقطية بمقاس 256، وهي الأوسع توافقا مع أي ودجت خرائط.
  static String rasterTiles({String style = 'streets-v12'}) =>
      'https://api.mapbox.com/styles/v1/mapbox/$style/tiles/256/{z}/{x}/{y}'
      '?access_token=$token';
}
