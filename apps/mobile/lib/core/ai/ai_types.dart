import 'package:flutter/material.dart';

/// هوية المساعد البصرية. كل تطبيق بيمرر ألوانه، والمساعد نفسه ما يعرفش حاجة
/// عن التطبيق اللي هو جواه.
class AiPalette {
  const AiPalette({
    required this.background,
    required this.surface,
    required this.accent,
    required this.accentAlt,
    required this.text,
    required this.muted,
    required this.border,
    this.onAccent = Colors.white,
    this.headerGradient,
  });

  final Color background;
  final Color surface;
  final Color accent;
  final Color accentAlt;
  final Color text;
  final Color muted;
  final Color border;
  final Color onAccent;
  final Gradient? headerGradient;

  Gradient get accentGradient =>
      headerGradient ??
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[accent, accentAlt],
      );
}

enum AiRole { user, assistant }

/// رسالة واحدة في الشات.
class AiMessage {
  AiMessage({required this.role, required this.text, this.failed = false});

  final AiRole role;
  String text;
  bool failed;
}

enum AiFailure { missingKey, network, service, unknown }

/// خطأ المساعد بشكل يصلح للعرض للمستخدم مباشرة.
class AiException implements Exception {
  const AiException(this.message, {this.kind = AiFailure.unknown});

  final String message;
  final AiFailure kind;

  @override
  String toString() => message;
}

/// إعداد المساعد لتطبيق واحد: الدور، الهوية، ومصدر المعطيات.
class AiConfig {
  const AiConfig({
    required this.palette,
    required this.title,
    required this.greeting,
    required this.systemPrompt,
    this.suggestions = const <String>[],
    this.contextBuilder,
    this.fontFamily = 'Cairo',
    this.appId = '',
    this.proxyUrl = const String.fromEnvironment('AI_PROXY_URL'),
    this.maxTokens = 900,
    this.temperature = 0.4,
    this.disclaimer = 'المساعد ممكن يغلط. راجع التفاصيل قبل ما تأكد أي طلب.',
  });

  final AiPalette palette;
  final String title;
  final String greeting;
  final String systemPrompt;
  final List<String> suggestions;

  /// بيرجع معطيات حالية من التطبيق (متاجر، رحلات، إعلانات) تتضاف لسياق الموديل.
  final Future<String> Function()? contextBuilder;

  final String fontFamily;

  /// معرّف التطبيق عند البروكسي: zuno / ride / motaathir.
  final String appId;

  /// عنوان البروكسي. مفتاح NVIDIA عايش على السيرفر، ومش بيوصل للتطبيق أبدًا.
  final String proxyUrl;
  final int maxTokens;
  final double temperature;
  final String disclaimer;

  /// المساعد شغال بس لما البروكسي يتحدد وقت البناء.
  bool get isConfigured =>
      proxyUrl.trim().isNotEmpty && appId.trim().isNotEmpty;

  /// عنوان البروكسي بشكل يصلح للعرض في رسالة الخطأ.
  String get proxyHost {
    final value = proxyUrl.trim();
    if (value.isEmpty) return 'غير مضبوط';
    final uri = Uri.tryParse(value);
    return uri == null ? value : (uri.host.isEmpty ? value : uri.host);
  }
}
