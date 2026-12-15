// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'النقل الذكي';

  @override
  String get appTitleDriver => 'النقل الذكي للسائق';

  @override
  String get navRide => 'الرحلة';

  @override
  String get navTrips => 'رحلاتي';

  @override
  String get navAccount => 'حسابي';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get navEarnings => 'الأرباح';

  @override
  String get navDocuments => 'مستنداتي';

  @override
  String get demoBanner =>
      'نسخة تجريبية: البيانات المعروضة للعرض فقط وغير موصولة بالخدمة بعد.';

  @override
  String get whereTo => 'إلى أين؟';

  @override
  String get whereToSubtitle => 'حدد نقطة الانطلاق والوجهة';

  @override
  String get shortcuts => 'اختصارات';

  @override
  String get shortcutHome => 'المنزل';

  @override
  String get shortcutWork => 'العمل';

  @override
  String get shortcutEmergency => 'الطوارئ';

  @override
  String get pricingTitle => 'طريقة التسعير';

  @override
  String get pricingFixed =>
      'سعر ثابت محسوب من التعريفة المعتمدة، ويظهر لك قبل التأكيد.';

  @override
  String get pricingNegotiation =>
      'التفاوض وعرض السعر يُضاف في الإصدار الثاني.';

  @override
  String get mapYourLocation => 'موقعك الحالي على الخريطة';

  @override
  String get mapRoute => 'مسار الرحلة على الخريطة';

  @override
  String get mapArea => 'منطقتك على الخريطة';

  @override
  String get mapPlaceholder => 'الخريطة تُضاف بعد اختيار مزود الخرائط';

  @override
  String get requestTitle => 'طلب رحلة';

  @override
  String get pickup => 'الانطلاق';

  @override
  String get destination => 'الوجهة';

  @override
  String get pickupDemo => 'نقطة الانطلاق الحالية';

  @override
  String get destinationDemo => 'وجهة تجريبية';

  @override
  String get estimatedFare => 'السعر التقديري';

  @override
  String distanceAndTime(String km, String minutes) {
    return '$km كم تقريبا · $minutes دقيقة';
  }

  @override
  String get confirmRide => 'تأكيد الطلب';

  @override
  String get sending => 'جاري إرسال الطلب...';

  @override
  String get cashNote =>
      'الدفع نقدا للسائق. تأكيدك يعني الموافقة على السعر المعروض.';

  @override
  String get trackingTitle => 'متابعة الرحلة';

  @override
  String get rideStatus => 'حالة الرحلة';

  @override
  String get shareRide => 'مشاركة';

  @override
  String get callDriver => 'اتصال';

  @override
  String get emergency => 'الطوارئ';

  @override
  String actionNotReady(String action) {
    return '$action سيتوفر بعد ربط الخدمة.';
  }

  @override
  String get trackingNote =>
      'هذه الشاشة تعرض بيانات تجريبية حتى يتم ربط خدمة الرحلات.';

  @override
  String get historyTitle => 'رحلاتي';

  @override
  String get historyEmpty =>
      'لا توجد رحلات بعد. اطلب رحلتك الأولى من الشاشة الرئيسية.';

  @override
  String tripSubtitle(String status, String km) {
    return '$status · $km كم';
  }

  @override
  String get accountTitle => 'حسابي';

  @override
  String get demoAccount => 'حساب تجريبي';

  @override
  String roleLabel(String role) {
    return 'الدور: $role';
  }

  @override
  String get roleRider => 'راكب';

  @override
  String get roleDriver => 'سائق';

  @override
  String get verifyPhone => 'التحقق من رقم الهاتف';

  @override
  String get verifyPhoneLater => 'يُضاف في المرحلة الثانية';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyLater => 'تُكتب قبل الإطلاق';

  @override
  String get supportTitle => 'الدعم والطوارئ';

  @override
  String get supportLater => 'أرقام التشغيل تُعتمد قبل الإطلاق';

  @override
  String get versionLabel => 'إصدار تجريبي 0.1.0';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get driverRequestsTitle => 'طلبات الرحلات';

  @override
  String get online => 'مستعد للرحلات';

  @override
  String get offline => 'غير مستعد';

  @override
  String get onlineSubtitle => 'ستظهر لك طلبات الركاب القريبة.';

  @override
  String get offlineSubtitle => 'لن تصلك طلبات حتى تفعّل الاستقبال.';

  @override
  String get demoRequest => 'طلب تجريبي';

  @override
  String distanceLine(String km, String minutes) {
    return '$km كم · $minutes دقيقة';
  }

  @override
  String get acceptRequest => 'قبول الطلب';

  @override
  String get currentRideTitle => 'الرحلة الحالية';

  @override
  String get currentStatus => 'الحالة الحالية';

  @override
  String fareShown(String fare) {
    return 'السعر المعروض: $fare';
  }

  @override
  String get commissionNote => 'عمولة المنصة تُحسب من إعدادات الإدارة.';

  @override
  String get arrivedAtPickup => 'وصلت لنقطة الانطلاق';

  @override
  String get startRide => 'بدأت الرحلة';

  @override
  String get finishRide => 'إنهاء الرحلة';

  @override
  String get rideFinished => 'انتهت الرحلة.';

  @override
  String get earningsTitle => 'الأرباح';

  @override
  String get todayEarnings => 'أرباح اليوم';

  @override
  String get earningsNote =>
      'تظهر الأرباح بعد ربط الخدمة وحساب العمولة من إعدادات الإدارة.';

  @override
  String get tripLog => 'سجل الرحلات';

  @override
  String get tripLogEmpty => 'فارغ في النسخة التجريبية';

  @override
  String get wallet => 'المحفظة';

  @override
  String get walletLater => 'تُضاف في الإصدار الثاني';

  @override
  String get documentsTitle => 'مستنداتي';

  @override
  String get docsPending =>
      'حسابك غير معتمد بعد. لا تصلك طلبات قبل مراجعة المستندات واعتماد الحساب.';

  @override
  String get notUploaded => 'لم يُرفع';

  @override
  String get upload => 'رفع';

  @override
  String get uploadLater => 'رفع المستندات يُفعّل بعد ربط خدمة التخزين.';

  @override
  String get docLicense => 'رخصة القيادة';

  @override
  String get docVehicleLicense => 'رخصة المركبة';

  @override
  String get docNationalId => 'البطاقة الشخصية';

  @override
  String get docVehiclePhotos => 'صور المركبة من الخارج والداخل';

  @override
  String get rideStatus_requested => 'مطلوبة';

  @override
  String get rideStatus_searching => 'جاري البحث عن سائق';

  @override
  String get rideStatus_offered => 'بانتظار قبول العرض';

  @override
  String get rideStatus_assigned => 'تم إسناد الرحلة';

  @override
  String get rideStatus_driverArriving => 'السائق في الطريق';

  @override
  String get rideStatus_inProgress => 'الرحلة جارية';

  @override
  String get rideStatus_completed => 'مكتملة';

  @override
  String get rideStatus_cancelled => 'ملغاة';

  @override
  String get rideStatus_expired => 'منتهية الصلاحية';

  @override
  String get rideStatus_noDriverFound => 'لا يوجد سائق متاح';

  @override
  String get demoDriverName => 'سائق تجريبي';

  @override
  String get searchDestination => 'ابحث عن مكان';

  @override
  String get tapMapHint => 'اضغط على الخريطة لتحديد الوجهة';

  @override
  String get pickOnMap => 'تحديد من الخريطة';

  @override
  String get confirmDestination => 'تأكيد الوجهة';

  @override
  String get searching => 'جاري البحث...';

  @override
  String get noPlacesFound => 'لا توجد نتائج';

  @override
  String routeSummary(String km, String minutes) {
    return '$km كم · $minutes دقيقة';
  }

  @override
  String get mapTokenMissing =>
      'الخريطة غير مهيأة بعد. أضف مفتاح الخرائط إلى البناء.';

  @override
  String get mapUnavailable => 'تعذر تحميل الخريطة.';

  @override
  String get pickupLabel => 'الانطلاق';

  @override
  String get routingFailed => 'تعذر حساب المسار. حاول مرة أخرى.';

  @override
  String get recentPlaces => 'الأماكن الأخيرة';

  @override
  String get noRecentPlaces => 'لا توجد أماكن أخيرة بعد';

  @override
  String get moveMapHint => 'حرّك الخريطة لاختيار الموقع';

  @override
  String get useThisAddress => 'تأكيد الموقع';

  @override
  String get searchPlaceHint => 'اكتب اسم المكان أو الشارع';

  @override
  String get fareModeFixed => 'سعر ثابت';

  @override
  String get fareModeNegotiate => 'اقترح سعرك';

  @override
  String get systemFare => 'السعر المقترح من النظام';

  @override
  String get yourFare => 'سعرك المقترح';

  @override
  String get offerRule => 'يجب أن يكون السعر لا يقل عن 60% من السعر المقترح';

  @override
  String get sendOffer => 'إرسال العرض للسائقين';

  @override
  String get offerSentDemo =>
      'عرضك وصل للتجربة فقط: التفاوض يُفعّل بعد ربط الخدمة بالسائقين.';

  @override
  String get requestRideCta => 'اطلب الرحلة';
}
