import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../models/chat_models.dart';
import '../providers/chats_provider.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  bool _showSearch = false;

  @override
  Widget build(BuildContext context) {
    final chatsState = ref.watch(chatsProvider);
    final threads = chatsState.filteredThreads;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              const Text(
                'Chats',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE6DFD6)),
                ),
                child: IconButton(
                  onPressed: () {
                    setState(() => _showSearch = !_showSearch);
                    if (!_showSearch) {
                      ref.read(chatsProvider.notifier).setSearchQuery('');
                    }
                  },
                  icon: Icon(
                    _showSearch ? Icons.close : Icons.search_rounded,
                    color: _ink,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              autofocus: true,
              cursorColor: _coral,
              style: const TextStyle(fontSize: 15, color: _ink),
              onChanged: (v) =>
                  ref.read(chatsProvider.notifier).setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Search matches or messages...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2DBD2)),
                ),
              ),
            ),
          ),

        if (chatsState.newMatches.isEmpty && threads.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 44,
                      color: _muted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No matches or messages yet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Connect your backend API to load matches and chats.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: _muted),
                    ),
                  ],
                ),
              ),
            ),
          )
        else ...[
          // New matches
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'New matches',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: chatsState.newMatches.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final match = chatsState.newMatches[index];
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: match.hasNewHighlight
                            ? Border.all(color: _coral, width: 2)
                            : null,
                      ),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: match.gradient,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            match.avatarAsset,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      match.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Messages',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Messages list
          Expanded(
            child: ListView.builder(
              itemCount: threads.length,
              itemBuilder: (context, index) {
                final thread = threads[index];
                return _ChatThreadTile(
                  thread: thread,
                  onTap: () {
                    ref.read(chatsProvider.notifier).markThreadRead(thread.id);
                    context.push(AppRouter.chatDetail, extra: thread.id);
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _ChatThreadTile extends StatelessWidget {
  final ChatThreadModel thread;
  final VoidCallback onTap;

  const _ChatThreadTile({required this.thread, required this.onTap});

  static const Color _coral = Color(0xFFD9381E);
  static const Color _ink = Color(0xFF1B1724);
  static const Color _muted = Color(0xFF5D5968);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: thread.isGroup
            ? const Color(0xFFF3EDE4)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(thread.isGroup ? 14 : 26),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: thread.avatarGradient,
                ),
              ),
              child: thread.isGroup
                  ? const Icon(
                      Icons.people_outline_rounded,
                      color: Colors.white,
                      size: 26,
                    )
                  : (thread.avatarAsset != null
                      ? ClipOval(
                          child: Image.asset(
                            thread.avatarAsset!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : null),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        thread.timeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: thread.unreadCount > 0
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: thread.unreadCount > 0 ? _coral : _muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (thread.isReadByOther) ...[
                        const Icon(
                          Icons.done_all_rounded,
                          size: 16,
                          color: Color(0xFF2EA3F2),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          thread.lastMessage,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: thread.unreadCount > 0 ? _ink : _muted,
                            fontWeight: thread.unreadCount > 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (thread.unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: _coral,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${thread.unreadCount}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
