import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/chat_models.dart';
import '../providers/chats_provider.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String threadId;

  const ChatDetailScreen({super.key, required this.threadId});

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  static const Color _bg = Color(0xFFFBF7F2);
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgController.text;
    if (text.trim().isEmpty) return;
    ref.read(chatsProvider.notifier).sendMessage(widget.threadId, text);
    _msgController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final threads = ref.watch(chatsProvider).threads;
    final thread = threads.firstWhere(
      (t) => t.id == widget.threadId,
      orElse: () => threads.first,
    );

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left, size: 28, color: _ink),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: thread.avatarGradient),
              ),
              child: thread.avatarAsset != null
                  ? ClipOval(
                      child: Image.asset(
                        thread.avatarAsset!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  thread.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                Text(
                  thread.isOnline ? 'Online' : 'Recently active',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: thread.isOnline ? const Color(0xFF0D6E5E) : _muted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: _ink),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (value) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$value selected (dummy mode)')),
              );
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'View profile', child: Text('View profile')),
              PopupMenuItem(value: 'Unmatch', child: Text('Unmatch')),
              PopupMenuItem(value: 'Block', child: Text('Block')),
              PopupMenuItem(
                value: 'Report',
                child: Text(
                  'Report',
                  style: TextStyle(color: _coral, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              itemCount: thread.messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EAE1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'You matched 2 days ago. Never send money or share OTPs with anyone you meet here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: _muted),
                    ),
                  );
                }

                final msg = thread.messages[index - 1];
                return _MessageBubble(message: msg);
              },
            ),
          ),

          // Input bar
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFECE6DF))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _bg,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2DBD2)),
                    ),
                    child: const Icon(
                      Icons.image_outlined,
                      color: _ink,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      cursorColor: _coral,
                      style: const TextStyle(fontSize: 15, color: _ink),
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message ${thread.title}',
                        filled: true,
                        fillColor: _bg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2DBD2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2DBD2)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: _coral,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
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

class _MessageBubble extends StatelessWidget {
  final ChatMessageItem message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final align =
        message.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bgColor = message.isMe ? const Color(0xFFD9381E) : Colors.white;
    final textColor = message.isMe ? Colors.white : const Color(0xFF1B1724);

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.74,
          ),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: message.isMe
                ? null
                : Border.all(color: const Color(0xFFE6DFD6)),
          ),
          child: Text(
            message.text,
            style: TextStyle(fontSize: 14.5, color: textColor, height: 1.35),
          ),
        ),
        if (message.footerNote != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  message.footerNote!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF5D5968),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.done_all_rounded,
                  size: 14,
                  color: Color(0xFF2EA3F2),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
