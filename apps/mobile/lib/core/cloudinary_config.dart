/// إعدادات رفع الصور إلى Cloudinary.
///
/// نستخدم رفع غير موقّع (unsigned upload preset) مقيّد بمجلد smartride،
/// فالملف يتحول مباشرة من التطبيق بدون أي مفتاح سري داخل الـAPK.
class CloudinaryConfig {
  const CloudinaryConfig._();

  /// اسم السحابة في حساب Cloudinary (نفس حساب تطبيق متعثر).
  static const String cloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD',
    defaultValue: 'dcejyckt',
  );

  /// الـpreset غير الموقّع المستخدم في متعثر، ومقيّد بمجلد listings،
  /// فنرفع تحته في مجلد فرعي خاص بـSmart Ride.
  static const String uploadPreset = String.fromEnvironment(
    'CLOUDINARY_PRESET',
    defaultValue: 'motaathir_listings',
  );

  /// مجلد التخزين داخل الحساب.
  static const String folder = 'motaathir/listings/smartride';

  static bool get isConfigured => cloudName.isNotEmpty;

  static Uri get uploadUri => Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );
}
