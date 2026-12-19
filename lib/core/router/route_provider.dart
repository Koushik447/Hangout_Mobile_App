import 'package:acadion_mobile_app/core/router/app_router.dart';
import 'package:acadion_mobile_app/features/chats/screens/chat_detail_screen.dart';
import 'package:acadion_mobile_app/features/discover/models/discover_profile_model.dart';
import 'package:acadion_mobile_app/features/discover/screens/match_celebration_screen.dart';
import 'package:acadion_mobile_app/features/home/screens/home_shell_screen.dart';
import 'package:acadion_mobile_app/features/interests/screens/interests_setup_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/models/legal_document_type.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/legal_document_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_otp_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_profile_setup_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_welcome_screen.dart';
import 'package:acadion_mobile_app/features/profile/screens/buy_credits_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_owner_screen.dart';
import '../providers/auth_state_provider.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRouter.meetlyWelcome,
    refreshListenable: authState,
    redirect: (context, state) {
      if (authState.isLoading) return null;

      final loc = state.matchedLocation;
      final isPublicAuth = loc == AppRouter.meetlyWelcome ||
          loc == AppRouter.meetlyOtp ||
          loc == AppRouter.legalDocument ||
          loc == AppRouter.login ||
          loc == AppRouter.registerOwner;

      if (!authState.isAuthenticated && !isPublicAuth) {
        return AppRouter.meetlyWelcome;
      }

      if (authState.isAuthenticated &&
          (loc == AppRouter.meetlyWelcome ||
              loc == AppRouter.login ||
              loc == AppRouter.registerOwner)) {
        return AppRouter.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRouter.login,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: AppRouter.registerOwner,
        builder: (context, state) => const RegisterOwnerScreen(),
      ),
      GoRoute(
        path: AppRouter.home,
        builder: (context, state) => const HomeShellScreen(),
      ),
      GoRoute(
        path: AppRouter.meetlyWelcome,
        builder: (context, state) => const MeetlyWelcomeScreen(),
      ),
      GoRoute(
        path: AppRouter.meetlyOtp,
        builder: (context, state) => const MeetlyOtpScreen(),
      ),
      GoRoute(
        path: AppRouter.meetlyProfileSetup,
        builder: (context, state) => const MeetlyProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRouter.matchCelebration,
        builder: (context, state) {
          final profile = state.extra as DiscoverProfileModel;
          return MatchCelebrationScreen(matchedProfile: profile);
        },
      ),
      GoRoute(
        path: AppRouter.chatDetail,
        builder: (context, state) {
          final threadId = state.extra as String? ?? 't1';
          return ChatDetailScreen(threadId: threadId);
        },
      ),
      GoRoute(
        path: AppRouter.buyCredits,
        builder: (context, state) => const BuyCreditsScreen(),
      ),
      GoRoute(
        path: AppRouter.legalDocument,
        builder: (context, state) {
          final type = state.extra as LegalDocumentType? ??
              LegalDocumentType.termsOfService;
          return LegalDocumentScreen(type: type);
        },
      ),
      GoRoute(
        path: AppRouter.interestsSetup,
        builder: (context, state) => const InterestsSetupScreen(),
      ),
    ],
  );
});
