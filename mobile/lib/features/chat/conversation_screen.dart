import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/components.dart';
import 'app_drawer.dart';

class _ChatMsg {
  final String role;
  String text;
  _ChatMsg({required this.role, required this.text});
}

/// B2 Conversation avec streaming SSE reel
class ConversationScreen extends StatefulWidget {
  final String conversationId;
  final String? initialPrompt;

  const ConversationScreen({
    super.key,
    required this.conversationId,
    this.initialPrompt,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _ctrl = TextEditingController();
  final _messages = <_ChatMsg>[];
  StreamSubscription<SseEvent>? _sub;
  bool _streaming = false;

  @override
  void initState() {
    super.initState();
    _loadHistory().then((_) {
      if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
        _send(widget.initialPrompt!);
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final res = await apiClient.dio.get('/conversations/${widget.conversationId}');
      final data = res.data as Map<String, dynamic>?;
      final rows = (data?['messages'] as List?) ?? [];
      if (mounted) {
        setState(() {
          _messages.clear();
          for (final row in rows) {
            final map = row as Map<String, dynamic>;
            final blocks = (map['blocks'] as List?) ?? [];
            final text = blocks
                .whereType<Map>()
                .where((b) => b['type'] == 'text')
                .map((b) => b['text']?.toString() ?? '')
                .join('\n');
            _messages.add(_ChatMsg(role: map['role'] as String, text: text));
          }
        });
      }
    } catch (_) {}
  }

  void _send(String text) {
    final clean = text.trim();
    if (clean.isEmpty || _streaming) return;
    _ctrl.clear();

    final assistant = _ChatMsg(role: 'assistant', text: '');
    setState(() {
      _messages.add(_ChatMsg(role: 'user', text: clean));
      _messages.add(assistant);
      _streaming = true;
    });

    _sub = apiClient
        .streamMessage(conversationId: widget.conversationId, content: clean)
        .listen(
      (event) {
        if (!mounted) return;
        if (event.event == 'block_delta') {
          setState(() => assistant.text += (event.data['text']?.toString() ?? ''));
        } else if (event.event == 'error') {
          setState(() => assistant.text = event.data['message']?.toString() ?? 'Une erreur est survenue. Reessayez.');
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            assistant.text = 'Une erreur est survenue. Reessayez.';
            _streaming = false;
          });
        }
      },
      onDone: () {
        if (mounted) setState(() => _streaming = false);
      },
    );
  }

  void _stop() {
    _sub?.cancel();
    setState(() => _streaming = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('STYDEEN PY AI', overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const StydenIcon('plus'),
            onPressed: () => context.go('/b1'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.s16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isUser = m.role == 'user';
                if (isUser) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
                      decoration: BoxDecoration(
                        color: c.userBubble,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(6),
                        ),
                      ),
                      child: Text(m.text),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: MarkdownBody(data: m.text.isEmpty && _streaming ? '...' : m.text),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppRadii.composer),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        hintText: 'Ecrivez votre message',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _streaming ? _stop : () => _send(_ctrl.text),
                    icon: StydenIcon(_streaming ? 'stop' : 'send', color: c.accent),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
