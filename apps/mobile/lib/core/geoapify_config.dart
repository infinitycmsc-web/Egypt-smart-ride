/// مفتاح Geoapify للبحث عن الأماكن ونقاط الاهتمام. يُمرَّر وقت البناء
/// عبر `--dart-define=GEOAPIFY_KEY=...` ولا يُحفظ في المستودع.
class GeoapifyConfig {
  const GeoapifyConfig._();

  static const String key = String.fromEnvironment('GEOAPIFY_KEY');

  static bool get hasKey => key.isNotEmpty;
}
