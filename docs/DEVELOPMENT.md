# دليل التطوير

## بنية المستودع

```
apps/mobile      تطبيق Flutter واحد، نسختان: راكب وسائق
services/api     خدمة NestJS (الأسعار الآن، الرحلات والمصادقة في المراحل التالية)
apps/admin       لوحة إدارة React (هيكل أولي)
infra            docker-compose لقاعدة PostGIS و Redis
docs             وثيقة النطاق وهذا الدليل
```

## تشغيل التطبيق

```
cd apps/mobile
flutter pub get
flutter run -t lib/main_rider.dart    # تطبيق الراكب
flutter run -t lib/main_driver.dart   # تطبيق السائق
```

نسختا الراكب والسائق لهما معرّفان مختلفان (`com.smartride.eg.rider` و
`com.smartride.eg.driver`) وتُبنيان بأمر واحد لكل نسخة:

```
flutter build apk --release --flavor rider  -t lib/main_rider.dart
flutter build apk --release --flavor driver -t lib/main_driver.dart
```

كل بناء على الفرع `main` ينشر النسختين على إصدار `test-build` للتركيب على الهاتف.
هذه النسخ موقعة بمفتاح تجريبي وليست للنشر على المتاجر.

## اللغة

- كل النصوص في `apps/mobile/lib/l10n/app_ar.arb` و `app_en.arb`، والترجمة تُولد
  تلقائيا عند `flutter pub get` في `lib/l10n/generated`.
- الاتجاه يتغير مع اللغة: العربية من اليمين لليسار والإنجليزية من اليسار لليمين.
- مبدل اللغة في شاشة «حسابي»، ويُحفظ اختيار المستخدم على الجهاز.
- أي نص جديد يضاف في الملفين معا، ولا يُكتب نص عربي داخل كود الشاشات.

## الخدمة

```
cd services/api
npm install
npm run build && npm test
npm start            # http://localhost:3000/v1/health
```

- `GET /v1/health` فحص حالة.
- `POST /v1/pricing/quote` بالمدخلات `distanceKm` و `durationMinutes` يرجع السعر
  والعمولة وأرباح السائق بالجنيه المصري.

## قاعدة البيانات (محليا)

```
cd infra
cp .env.example .env
docker compose up -d
```

PostGIS على المنفذ 5432 و Redis على 6379. لم تُضف الهجرات بعد.

## قواعد ثابتة

- الجنيه المصري هو العملة الوحيدة، ولا تُكتب أسعار ثابتة داخل التطبيق: التعريفة
  تأتي من الخدمة وإعدادات الإدارة.
- لا تُرفع مفاتيح أو أسرار إلى المستودع، ولا ملفات `google-services.json` أو
  `key.properties`.
- أي تغيير في حالة الرحلة يُسجل من غيّره ووقته في الخدمة.
