import 'package:acadion_mobile_app/core/router/app_router.dart';
import 'package:acadion_mobile_app/features/chats/screens/chat_detail_screen.dart';
import 'package:acadion_mobile_app/features/discover/models/discover_profile_model.dart';
import 'package:acadion_mobile_app/features/discover/screens/match_celebration_screen.dart';
import 'package:acadion_mobile_app/features/home/screens/home_shell_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/models/legal_document_type.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/legal_document_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_otp_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_profile_setup_screen.dart';
import 'package:acadion_mobile_app/features/meetly_auth/screens/meetly_welcome_screen.dart';
import 'package:acadion_mobile_app/features/profile/screens/buy_credits_screen.dart';
import 'package:acadion_mobile_app/features/owner/dashboard/presentation/screens/owner_dashboard_screen_v2.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/academic_year_screen.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/create_department_screen.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/departments_screen.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/designation_screen.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/create_designation_screen.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/screens/roles_screen.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/screens/staff_screen.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/screens/add_staff_screen.dart';
import 'package:acadion_mobile_app/features/owner/holidays_event/screens/holiday_list_screen.dart';
import 'package:acadion_mobile_app/features/owner/standards/screens/standard_screen.dart';
import 'package:acadion_mobile_app/features/owner/subject/screens/subject_screen.dart';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_owner_screen.dart';
import '../../features/owner/school_settings/presentation/screens/create_academic_year_screen.dart';
import '../../features/owner/student_manager/presentation/screens/admission_screen.dart';
import '../../features/owner/student_manager/presentation/screens/admission_success_screen.dart';
import '../providers/auth_state_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRouter.meetlyWelcome,
    refreshListenable: authState,
      redirect: (context, state) {
        // ⛔ WAIT until auth is restored
        if (authState.isLoading) return null;  // change it with splash path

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
        path: AppRouter.dashboard,
        builder: (context, state) => const OwnerDashboardScreenV2(),
      ),
      GoRoute(
        path: AppRouter.admission,
        builder: (context, state) => const AdmissionScreen(),
      ),
      GoRoute(
        path: AppRouter.admissionSuccess,
        builder: (context, state) {
          final studentName = state.extra as String? ?? '';
          return AdmissionSuccessScreen(studentName: studentName);
        },
      ),
      GoRoute(
        path: AppRouter.staffManager,
        builder: (context, state) => const StaffScreen(),
      ),
      GoRoute(
        path: AppRouter.addStaff,
        builder: (context, state) => const AddStaffScreen(),
      ),
      GoRoute(
        path: AppRouter.academicYear,
        builder: (context, state)=> const AcademicYearScreen()
      ),
      GoRoute(
        path: AppRouter.createAcademicYear,
        builder: (context, state)=> const CreateAcademicYearScreen()
      ),
      GoRoute(
          path: AppRouter.department,
        builder: (context, state) => const DepartmentsScreen(),
      ),
      GoRoute(
        path: AppRouter.createDepartment,
        builder: (context, state) => const CreateDepartment(),
      ),
      GoRoute(
        path: AppRouter.designation,
        builder: (context, state) => const DesignationScreen(),
      ),
      GoRoute(
        path: AppRouter.createDesignation,
        builder: (context, state) => const CreateDesignationScreen(),
      ),
      GoRoute(
        path: AppRouter.roles,
        builder: (context, state) => const RolesScreen(),
      ),
      GoRoute(
        path: AppRouter.holidays,
        builder: (context, state) => const HolidayListScreen(),
      ),
      GoRoute(
        path: AppRouter.standards,
        builder: (context, state) => const StandardScreen(),
      ),
      GoRoute(
        path: AppRouter.subjects,
        builder: (context, state) => const SubjectScreen(),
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
    ],

  );
});
