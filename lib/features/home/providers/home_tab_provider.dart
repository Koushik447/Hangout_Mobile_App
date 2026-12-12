import 'package:flutter_riverpod/legacy.dart';

/// Holds the active tab index for the Meetly bottom navigation bar.
/// 0: Discover, 1: Hangouts, 2: Chats, 3: Profile
final homeTabProvider = StateNotifierProvider<HomeTabNotifier, int>(
  (ref) => HomeTabNotifier(),
);

class HomeTabNotifier extends StateNotifier<int> {
  HomeTabNotifier() : super(0);

  void changeTab(int index) {
    if (index < 0 || index > 3 || state == index) return;
    state = index;
  }
}
