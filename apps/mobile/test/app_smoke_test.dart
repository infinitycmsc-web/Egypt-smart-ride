import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_ride/app.dart';
import 'package:smart_ride/core/app_config.dart';
import 'package:smart_ride/core/locale_controller.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await localeController.setLanguage('ar');
  });

  testWidgets('rider shell opens in Arabic and lays out right to left', (tester) async {
    await tester.pumpWidget(const SmartRideApp(role: AppRole.rider));
    await tester.pumpAndSettle();

    expect(find.text('النقل الذكي'), findsOneWidget);
    expect(find.text('إلى أين؟'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('إلى أين؟'))),
      TextDirection.rtl,
    );
  });

  testWidgets('switching to English lays out left to right', (tester) async {
    await localeController.setLanguage('en');
    await tester.pumpWidget(const SmartRideApp(role: AppRole.rider));
    await tester.pumpAndSettle();

    expect(find.text('Where to?'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Where to?'))),
      TextDirection.ltr,
    );
  });

  testWidgets('driver shell shows the receiving switch', (tester) async {
    await tester.pumpWidget(const SmartRideApp(role: AppRole.driver));
    await tester.pumpAndSettle();

    expect(find.text('طلبات الرحلات'), findsOneWidget);
    expect(find.text('غير مستعد'), findsOneWidget);
  });
}
