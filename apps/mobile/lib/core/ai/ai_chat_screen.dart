import 'dart:async';

import 'package:flutter/material.dart';

import 'ai_client.dart';
import 'ai_types.dart';

/// شاشة المساعد الذكي. شاشة واحدة بتخدم التطبيقات التلاتة، والهوية والدور
/// بيجوا من AiConfig اللي كل تطبيق بيعمله.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key, required this.config});

  final AiConfig config;

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<AiMessage> _messages = <AiMessage>[];
  late final AiClient _client;
  StreamSubscription<String>? _subscription;
  bool _busy = false;

  AiConfig get _config => widget.config;
  AiPalette get _palette => widget.config.palette;

  @override
  void initState() {
    super.initState();
    _client = AiClient(config: widget.config);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _client.close();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  void _submit() {
    final text = _input.text.trim();
    if (text.isEmpty || _busy || !_config.isConfigured) return;
    _input.clear();
    setState(() {
      _messages.add(AiMessage(role: AiRole.user, text: text));
    });
    _ask();
  }

  void _retry() {
    if (_busy) return;
    setState(() {
      if (_messages.isNotEmpty && _messages.last.role == AiRole.assistant) {
        _messages.removeLast();
      }
    });
    _ask();
  }

  void _stop() {
    _subscription?.cancel();
    _subscription = null;
    setState(() {
      if (_messages.isNotEmpty &&
          _messages.last.role == AiRole.assistant &&
          _messages.last.text.trim().isEmpty) {
        _messages.last.text = 'وقفت الرد.';
      }
      _busy = false;
    });
  }

  Future<void> _ask() async {
    if (_messages.isEmpty || _messages.last.role != AiRole.user) return;

    final reply = AiMessage(role: AiRole.assistant, text: '');
    setState(() {
      _messages.add(reply);
      _busy = true;
    });
    _scrollToEnd();

    final history = List<AiMessage>.from(_messages)..removeLast();
    final done = Completer<void>();

    _subscription = _client.streamReply(history).listen(
      (delta) {
        if (!mounted) return;
        setState(() {
          reply.text = reply.text + delta;
        });
        _scrollToEnd();
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            reply.failed = true;
            reply.text = error is AiException
                ? error.message
                : 'حصلت مشكلة في المساعد. جرّب تاني.';
            _busy = false;
          });
        }
        if (!done.isCompleted) done.complete();
      },
      onDone: () {
        if (mounted) {
          setState(() {
            if (reply.text.trim().isEmpty) {
              reply.text = 'مفيش رد من المساعد دلوقتي. جرّب تاني.';
            }
            _busy = false;
          });
        }
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );

    await done.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _palette.background,
      appBar: AppBar(
        backgroundColor: _palette.surface,
        foregroundColor: _palette.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: _palette.accentGradient,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: _palette.onAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    _config.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: _config.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _palette.text,
                    ),
                  ),
                  Text(
                    'مدعوم بـ NVIDIA Nemotron',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: _config.fontFamily,
                      fontSize: 10.5,
                      color: _palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _palette.border),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _config.isConfigured ? _chat() : _unavailable(),
      ),
    );
  }

  Widget _chat() {
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
            children: <Widget>[
              _bubble(AiMessage(role: AiRole.assistant, text: _config.greeting)),
              for (final message in _messages) _bubble(message),
              if (_messages.isEmpty && _config.suggestions.isNotEmpty)
                _suggestions(),
            ],
          ),
        ),
        _composer(),
      ],
    );
  }

  Widget _suggestions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final suggestion in _config.suggestions)
            GestureDetector(
              onTap: () {
                _input.text = suggestion;
                _submit();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _palette.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _palette.border),
                ),
                child: Text(
                  suggestion,
                  style: TextStyle(
                    fontFamily: _config.fontFamily,
                    fontSize: 12,
                    color: _palette.text,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bubble(AiMessage message) {
    final isUser = message.role == AiRole.user;
    final style = TextStyle(
      fontFamily: _config.fontFamily,
      fontSize: 13,
      height: 1.65,
      color: isUser ? _palette.onAccent : _palette.text,
    );

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          gradient: isUser ? _palette.accentGradient : null,
          color: isUser ? null : _palette.surface,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(16),
            topEnd: const Radius.circular(16),
            bottomStart: Radius.circular(isUser ? 16 : 5),
            bottomEnd: Radius.circular(isUser ? 5 : 16),
          ),
          border: isUser ? null : Border.all(color: _palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (message.text.isEmpty && !isUser)
              Text(
                'بيكتب…',
                style: style.copyWith(color: _palette.muted),
              )
            else
              SelectableText(message.text, style: style),
            if (message.failed) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'البروكسي: ${_config.proxyHost}',
                style: TextStyle(
                  fontFamily: _config.fontFamily,
                  fontSize: 9,
                  color: _palette.muted,
                ),
              ),
              const SizedBox(height: 2),
              InkWell(
                onTap: _retry,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.refresh_rounded,
                        size: 15,
                        color: _palette.accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'جرّب تاني',
                        style: TextStyle(
                          fontFamily: _config.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _palette.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _composer() {
    return Container(
      decoration: BoxDecoration(
        color: _palette.surface,
        border: Border(top: BorderSide(color: _palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submit(),
                      style: TextStyle(
                        fontFamily: _config.fontFamily,
                        fontSize: 13,
                        color: _palette.text,
                      ),
                      decoration: InputDecoration(
                        hintText: 'اكتب سؤالك…',
                        hintStyle: TextStyle(
                          fontFamily: _config.fontFamily,
                          fontSize: 12.5,
                          color: _palette.muted,
                        ),
                        filled: true,
                        fillColor: _palette.background,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: _palette.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: _palette.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              BorderSide(color: _palette.accent, width: 1.4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 46,
                    height: 46,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _palette.accentGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        onPressed: _busy ? _stop : _submit,
                        icon: Icon(
                          _busy
                              ? Icons.stop_rounded
                              : Icons.arrow_upward_rounded,
                          size: 20,
                          color: _palette.onAccent,
                        ),
                        tooltip: _busy ? 'وقف' : 'ابعت',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                _config.disclaimer,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _config.fontFamily,
                  fontSize: 9.5,
                  color: _palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unavailable() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _palette.surface,
                shape: BoxShape.circle,
                border: Border.all(color: _palette.border),
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 28,
                color: _palette.muted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'المساعد الذكي مش متاح في النسخة دي',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _config.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _palette.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'التطبيق شغال عادي من غيره. المساعد بيرجع لوحده أول ما النسخة '
              'تتبني ومعاها المفتاح.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _config.fontFamily,
                fontSize: 12,
                height: 1.7,
                color: _palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
