import 'package:acadion_mobile_app/features/chats/providers/chats_provider.dart';
import 'package:acadion_mobile_app/features/chats/screens/chats_screen.dart';
import 'package:acadion_mobile_app/features/discover/screens/discover_screen.dart';
import 'package:acadion_mobile_app/features/hangouts/screens/hangouts_screen.dart';
import 'package:acadion_mobile_app/features/profile/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/home_tab_provider.dart';
import 'widgets/meetly_bottom_nav_bar.dart';

/// Main shell hosting the 4 Meetly tabs and the bottom navigation bar.
class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const Color _scaffoldBg = Color(0xFFFBF7F2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTabIndex = ref.watch(homeTabProvider);
    final unreadChatsCount = ref.watch(chatsProvider).threads.fold<int>(
          0,
          (sum, t) => sum + t.unreadCount,
        );

    return Scaffold(
      backgroundColor: _scaffoldBg,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 84),
          child: IndexedStack(
            index: currentTabIndex,
            children: const [
              DiscoverScreen(),
              HangoutsScreen(),
              ChatsScreen(),
              ProfileScreen(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MeetlyBottomNavBar(
        currentIndex: currentTabIndex,
        unreadChatsCount: unreadChatsCount,
        onTap: (index) => ref.read(homeTabProvider.notifier).changeTab(index),
      ),
    );
  }
}
