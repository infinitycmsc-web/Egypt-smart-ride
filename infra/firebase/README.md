# Firebase

مشروع Firebase: `smart-ride-eg` (اسمه في الواجهة Smart Ride EG)، رقم المشروع `737707430179`، خطة Spark بدون دفع.

- تطبيق الراكب: `com.smartride.eg.rider` — App ID `1:737707430179:android:cd886734ee926ebb34fc96`
- تطبيق السائق: `com.smartride.eg.driver` — App ID `1:737707430179:android:6f449500b993255934fc96`
- بصمة SHA-1 للإصدار مسجلة على التطبيقين: `BD:DB:DC:1F:65:47:E0:1E:F9:09:99:F2:B1:A1:FE:01:C4:D4:92:5E`
- Firestore في `eur3` (أوروبا)، وضع production.
- طرق الدخول: بريد وكلمة مرور (الأساسية)، والهاتف مفعّل كذلك.

الإعدادات تمرر في الكود داخل `apps/mobile/lib/core/firebase_config.dart` بدل ملف `google-services.json` حتى لا يحتاج البناء ملفات إضافية.

`firestore.rules` هو مصدر القواعد، وينشر من صفحة Firestore في وحدة التحكم.

## المجموعات

- `users/{uid}`: role, name, phone, email
- `drivers/{uid}`: name, vehicleModel, plate, licenseNumber, nationalId, status (pending/approved/rejected), isOnline, rating
- `rides/{rideId}`: riderId, driverId, pickup, dropoff, status, fareEgp, distanceKm, durationMinutes, statusHistory[]
- `rides/{rideId}/offers/{driverId}`: fareEgp, status
