import 'mapbox_config.dart';

/// مزوّد الخريطة المستخدم في التطبيق.
enum MapProvider { mapbox, google }

/// اختيار مزوّد الخريطة.
///
/// يُمرَّر وقت البناء: `--dart-define=MAP_PROVIDER=google` و
/// `--dart-define=GOOGLE_MAPS_KEY=...`. لا يُحفظ أي مفتاح في المستودع.
///
/// قاعدة الأمان: إن لم يوجد مفتاح Google نرجع إلى Mapbox، حتى لا يبقى
/// المستخدم بلا خريطة عاملة بينما لم يُنشأ المفتاح بعد.
class MapConfig {
  const MapConfig._();

  static const String requestedProvider =
      String.fromEnvironment('MAP_PROVIDER', defaultValue: 'mapbox');

  static const String googleMapsKey =
      String.fromEnvironment('GOOGLE_MAPS_KEY');

  static bool get hasGoogleKey => googleMapsKey.isNotEmpty;

  static MapProvider get provider {
    if (requestedProvider.trim().toLowerCase() == 'google' && hasGoogleKey) {
      return MapProvider.google;
    }
    return MapProvider.mapbox;
  }

  static bool get isGoogle => provider == MapProvider.google;

  static bool get isMapbox => provider == MapProvider.mapbox;

  /// هل يوجد مفتاح يسمح برسم خريطة أصلا؟
  static bool get hasMapAccess =>
      isGoogle ? hasGoogleKey : MapboxConfig.hasToken;

  /// اسم المزوّد كما يُعرض في شاشة الحساب.
  static String get providerLabel => isGoogle ? 'Google Maps' : 'Mapbox';
}
