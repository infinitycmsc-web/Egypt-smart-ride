/// عنوان خدمة التسعير. يُمرَّر وقت البناء عبر
/// `--dart-define=API_BASE_URL=https://...`. إن لم يُضبط، يعمل التطبيق
/// بالحساب المحلي فقط.
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get hasApi => baseUrl.isNotEmpty;
}
