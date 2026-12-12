import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/chat_models.dart';
import '../repo/chats_repo.dart';

class ChatsState {
  final List<NewMatchItem> newMatches;
  final List<ChatThreadModel> threads;
  final String searchQuery;

  const ChatsState({
    required this.newMatches,
    required this.threads,
    this.searchQuery = '',
  });

  List<ChatThreadModel> get filteredThreads {
    if (searchQuery.trim().isEmpty) return threads;
    final q = searchQuery.toLowerCase();
    return threads
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.lastMessage.toLowerCase().contains(q))
        .toList();
  }

  ChatsState copyWith({
    List<NewMatchItem>? newMatches,
    List<ChatThreadModel>? threads,
    String? searchQuery,
  }) {
    return ChatsState(
      newMatches: newMatches ?? this.newMatches,
      threads: threads ?? this.threads,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final chatsRepoProvider = Provider<ChatsRepo>((ref) => ChatsRepo());

final chatsProvider =
    StateNotifierProvider<ChatsNotifier, ChatsState>((ref) {
  final repo = ref.read(chatsRepoProvider);
  return ChatsNotifier(
    newMatches: repo.getDummyNewMatches(),
    threads: repo.getDummyThreads(),
  );
});

class ChatsNotifier extends StateNotifier<ChatsState> {
  ChatsNotifier({
    required List<NewMatchItem> newMatches,
    required List<ChatThreadModel> threads,
  }) : super(ChatsState(newMatches: newMatches, threads: threads));

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void markThreadRead(String threadId) {
    state = state.copyWith(
      threads: state.threads.map((t) {
        if (t.id != threadId) return t;
        return t.copyWith(unreadCount: 0);
      }).toList(),
    );
  }

  void sendMessage(String threadId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final newMsg = ChatMessageItem(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: trimmed,
      isMe: true,
    );

    state = state.copyWith(
      threads: state.threads.map((t) {
        if (t.id != threadId) return t;
        return t.copyWith(
          lastMessage: trimmed,
          timeLabel: 'Now',
          unreadCount: 0,
          messages: [...t.messages, newMsg],
        );
      }).toList(),
    );
  }
}
