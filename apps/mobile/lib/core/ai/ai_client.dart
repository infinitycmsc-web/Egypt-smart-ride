import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'ai_types.dart';

/// عميل المساعد: بيكلم البروكسي بتاعنا، والبروكسي هو اللي بيكلم NVIDIA.
/// مفتاح الموديل عايش على السيرفر، فمفيش أي سر جوّه التطبيق.
class AiClient {
  AiClient({required this.config, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final AiConfig config;
  final http.Client _http;

  void close() => _http.close();

  /// معرّف ثابت للجهاز، بيتحفظ أول مرة وبعدها بيتقرا.
  /// البروكسي بيحسب عليه حد الطلبات.
  static Future<String> deviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('ai_device_id');
      if (saved != null && saved.length >= 8) return saved;
      final fresh = 'dev-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
          '-${Random().nextInt(1 << 30).toRadixString(36)}';
      await prefs.setString('ai_device_id', fresh);
      return fresh;
    } catch (_) {
      return 'dev-temp-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Uri _endpoint() {
    final base = config.proxyUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (base.endsWith('/chat') || base.endsWith('/v1/chat')) {
      return Uri.parse(base);
    }
    return Uri.parse('$base/chat');
  }

  Stream<String> streamReply(List<AiMessage> history) async* {
    if (!config.isConfigured) {
      throw const AiException(
        'المساعد الذكي مش مفعّل في النسخة دي من التطبيق.',
        kind: AiFailure.missingKey,
      );
    }

    final device = await deviceId();
    final context = await _loadContext();

    final request = http.Request('POST', _endpoint());
    request.headers.addAll(<String, String>{
      'Content-Type': 'application/json',
      'Accept': 'text/event-stream',
    });
    request.body = jsonEncode(<String, dynamic>{
      'app': config.appId,
      'deviceId': device,
      'context': context,
      'messages': <Map<String, String>>[
        for (final message in history)
          <String, String>{
            'role': message.role == AiRole.user ? 'user' : 'assistant',
            'content': message.text,
          },
      ],
    });

    http.StreamedResponse response;
    try {
      response = await _http.send(request).timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const AiException(
        'المساعد مش بيرد دلوقتي. اتأكد من الإنترنت وجرّب تاني.',
        kind: AiFailure.network,
      );
    } catch (error) {
      debugPrint('AI proxy request failed: $error');
      throw const AiException(
        'مش قادر أوصل للمساعد. اتأكد من الإنترنت وجرّب تاني.',
        kind: AiFailure.network,
      );
    }

    if (response.statusCode != 200) {
      String detail = '';
      try {
        detail = await response.stream.bytesToString();
      } catch (_) {
        detail = '';
      }
      debugPrint(
        'AI proxy status ${response.statusCode}: '
        '${detail.length > 300 ? detail.substring(0, 300) : detail}',
      );
      throw AiException(
        _statusMessage(response.statusCode),
        kind: AiFailure.service,
      );
    }

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed == '[DONE]' || trimmed == 'data: [DONE]') break;
      final payload =
          trimmed.startsWith('data:') ? trimmed.substring(5).trim() : trimmed;
      if (payload.isEmpty || payload == '[DONE]') continue;
      final chunk = _extract(payload);
      if (chunk != null && chunk.isNotEmpty) yield chunk;
    }
  }

  /// بيقبل الشكلين: جزء SSE فيه delta، أو رد كامل فيه message.
  String? _extract(String payload) {
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return null;
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) return null;
      final choice = choices.first;
      if (choice is! Map) return null;
      final delta = choice['delta'];
      if (delta is Map && delta['content'] is String) {
        return delta['content'] as String;
      }
      final message = choice['message'];
      if (message is Map && message['content'] is String) {
        return message['content'] as String;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String _statusMessage(int status) {
    if (status == 429) {
      return 'الطلبات كتير على المساعد دلوقتي. استنى شوية وجرّب تاني.';
    }
    if (status == 503) {
      return 'المساعد مش متاح دلوقتي. جرّب تاني بعد شوية.';
    }
    if (status == 404) {
      return 'عنوان المساعد غلط في النسخة دي من التطبيق.';
    }
    if (status >= 500) {
      return 'خدمة المساعد واقعة دلوقتي. جرّب تاني بعد شوية.';
    }
    return 'المساعد رجّع خطأ ($status). جرّب تاني.';
  }

  Future<String> _loadContext() async {
    final builder = config.contextBuilder;
    if (builder == null) return '';
    try {
      final value = await builder();
      return value.trim();
    } catch (error) {
      debugPrint('AI context failed: $error');
      return '';
    }
  }
}
