import '../../../core/config/appConfig.dart';
import '../../../core/providers/auth_state_provider.dart';
import '../../chats/providers/chats_provider.dart';
import '../../chats/screens/chats_screen.dart';
import '../../discover/screens/discover_screen.dart';
import '../../hangouts/screens/hangouts_screen.dart';
import '../../profile/providers/meetly_user_provider.dart';
import '../../profile/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/home_tab_provider.dart';
import 'widgets/meetly_bottom_nav_bar.dart';

/// Main shell hosting the 4 Meetly tabs and the bottom navigation bar.
class HomeShellScreen extends ConsumerStatefulWidget {
  const HomeShellScreen({super.key});

  @override
  ConsumerState<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends ConsumerState<HomeShellScreen> {
  static const Color _scaffoldBg = Color(0xFFFBF7F2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Appconfig.useDummyData) return;
      final isAuth = ref.read(authStateProvider).isAuthenticated;
      final user = ref.read(meetlyUserProvider);
      final isLoading = ref.read(profileLoadingProvider);
      if (isAuth && user.id.isEmpty && !isLoading) {
        ref.read(meetlyUserProvider.notifier).loadProfile().catchError((_) => user);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
