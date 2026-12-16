import 'package:flutter/material.dart';

/// نظام التصميم: الألوان والأشكال والخطوط المستخدمة في التطبيقين ولوحة الإدارة.
/// مأخوذ من هوية المشروع: كحلي غامق، أصفر أساسي، أزرق ثانوي.
class AppColors {
  const AppColors._();

  static const Color navy = Color(0xFF0A2342);
  static const Color navyLight = Color(0xFF123E6E);
  static const Color navyDark = Color(0xFF06172D);
  static const Color yellow = Color(0xFFFFC42E);
  static const Color yellowDark = Color(0xFFE8A800);
  static const Color blue = Color(0xFF1565C0);
  static const Color blueLight = Color(0xFF2E86DE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF4F6FA);
  static const Color ink = Color(0xFF12233B);
  static const Color inkMuted = Color(0xFF6B7A90);
  static const Color success = Color(0xFF1E9E6A);
  static const Color danger = Color(0xFFD64545);
  static const Color line = Color(0xFFE3E8F0);
  /// لون الشعار: تركوازي هادئ يستخدم كلون ثانوي مساعد بجانب الأصفر.
  static const Color teal = Color(0xFF08BBA8);
  static const Color coral = Color(0xFFF55E3B);
}

/// المسافات والزوايا.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double radiusCard = 20;
  static const double radiusButton = 14;
  static const double radiusSheet = 28;
}

/// مقياس الخطوط.
class AppType {
  const AppType._();

  static const String fontFamily = 'Noto Kufi Arabic';

  static const TextStyle display = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: 1.25,
  );
  static const TextStyle title = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle section = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle fare = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );
}

/// سمة التطبيق كاملة من نظام التصميم.
ThemeData buildDesignSystemTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.yellow,
      surface: AppColors.surface,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.surfaceMuted,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: AppType.display.copyWith(color: AppColors.ink),
      titleLarge: AppType.title.copyWith(color: AppColors.ink),
      titleMedium: AppType.section.copyWith(color: AppColors.ink),
      bodyLarge: AppType.body.copyWith(color: AppColors.ink),
      bodyMedium: AppType.body.copyWith(color: AppColors.ink),
      bodySmall: AppType.caption.copyWith(color: AppColors.inkMuted),
      labelLarge: AppType.section.copyWith(
        color: AppColors.ink,
        fontSize: 15,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.navyDark,
        minimumSize: const Size(0, 54),
        textStyle: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.blue,
        side: const BorderSide(color: AppColors.blue, width: 1.5),
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.blue),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceMuted,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.surfaceMuted,
      selectedColor: AppColors.yellow,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
      ),
    ),
  );
}

/// خلفية كحلية متدرجة تُستخدم في شاشات الدخول والرئيسية.
class NavyGradientBackground extends StatelessWidget {
  const NavyGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.navyLight, AppColors.navy, AppColors.navyDark],
        ),
      ),
      child: child,
    );
  }
}

/// شعار التطبيق الحقيقي: مونوجرام SR من ملف الهوية، على خلفية شفافة.
class SmartRideLogo extends StatelessWidget {
  const SmartRideLogo({super.key, this.size = 96, this.withWordmark = false});

  final double size;

  /// يعرض الاسم الإنجليزي تحت المونوجرام (على خلفية فاتحة فقط، لأن الاسم كحلي).
  final bool withWordmark;

  @override
  Widget build(BuildContext context) {
    if (withWordmark) {
      return Image.asset(
        'assets/brand/logo_full.png',
        height: size,
        fit: BoxFit.contain,
      );
    }
    return Image.asset(
      'assets/brand/logo_mark.png',
      height: size,
      fit: BoxFit.contain,
    );
  }
}
