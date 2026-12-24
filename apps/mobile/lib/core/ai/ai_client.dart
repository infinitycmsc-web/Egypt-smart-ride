import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'ai_types.dart';

/// عميل بسيط لواجهة NVIDIA NIM المتوافقة مع OpenAI.
/// بيرجع الرد على هيئة أجزاء (SSE) عشان يتكتب في الشات وهو نازل.
class AiClient {
  AiClient({required this.config, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final AiConfig config;
  final http.Client _http;

  void close() => _http.close();

  Stream<String> streamReply(List<AiMessage> history) async* {
    if (!config.isConfigured) {
      throw const AiException(
        'المساعد الذكي مش مفعّل في النسخة دي من التطبيق.',
        kind: AiFailure.missingKey,
      );
    }

    final context = await _loadContext();
    final messages = <Map<String, String>>[
      <String, String>{'role': 'system', 'content': _system(context)},
      for (final message in history)
        <String, String>{
          'role': message.role == AiRole.user ? 'user' : 'assistant',
          'content': message.text,
        },
    ];

    final request = http.Request(
      'POST',
      Uri.parse('${config.baseUrl}/chat/completions'),
    );
    request.headers.addAll(<String, String>{
      'Authorization': 'Bearer ${config.apiKey}',
      'Content-Type': 'application/json',
      'Accept': 'text/event-stream',
    });
    request.body = jsonEncode(<String, dynamic>{
      'model': config.modelId,
      'messages': messages,
      'temperature': config.temperature,
      'max_tokens': config.maxTokens,
      'stream': true,
    });

    http.StreamedResponse response;
    try {
      response = await _http.send(request).timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const AiException(
        'المساعد مش بيرد دلوقتي. اتأكد من الإنترنت وجرّب تاني.',
        kind: AiFailure.network,
      );
    } catch (error) {
      debugPrint('AI request failed: $error');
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
        'AI status ${response.statusCode}: '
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

  /// بيقبل الشكلين: جزء SSE فيه delta، أو رد كامل فيه message (لو السيرفر
  /// رجّع JSON عادي بدل stream).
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
    if (status == 400 || status == 404) {
      return 'المساعد مش لاقي الموديل (${config.modelId}) — كود $status.';
    }
    if (status == 401 || status == 403) {
      return 'مفتاح المساعد مرفوض. النسخة دي محتاجة مفتاح جديد.';
    }
    if (status == 402) {
      return 'رصيد المساعد خلص. النسخة دي محتاجة مفتاح تاني.';
    }
    if (status == 429) {
      return 'المساعد مشغول دلوقتي (الطلبات كتير). جرّب بعد شوية.';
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

  String _system(String context) {
    if (context.isEmpty) return config.systemPrompt;
    return '${config.systemPrompt}\n\n'
        '== معطيات حالية من التطبيق ==\n'
        '$context\n'
        '== نهاية المعطيات ==\n'
        'استخدم المعطيات دي لو ليها علاقة بالسؤال، وما تخترعش حاجة مش موجودة فيها.';
  }
}
