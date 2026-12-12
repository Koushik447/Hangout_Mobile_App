import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/api/api_client.dart';
import '../../../core/config/appConfig.dart';
import '../../../core/providers/auth_state_provider.dart';
import '../../../core/storage/secure_storage.dart';
import '../../profile/providers/meetly_user_provider.dart';
import '../models/dummy_auth_session.dart';
import '../repo/meetly_auth_repo.dart';

enum AuthRouteTarget { onboarding, home }

class MeetlyAuthState {
  final bool isLoading;
  final String pendingPhone;
  final int expiresInSeconds;
  final String? devOtp;
  final String? error;

  const MeetlyAuthState({
    this.isLoading = false,
    this.pendingPhone = '',
    this.expiresInSeconds = 300,
    this.devOtp,
    this.error,
  });

  MeetlyAuthState copyWith({
    bool? isLoading,
    String? pendingPhone,
    int? expiresInSeconds,
    String? devOtp,
    String? error,
  }) {
    return MeetlyAuthState(
      isLoading: isLoading ?? this.isLoading,
      pendingPhone: pendingPhone ?? this.pendingPhone,
      expiresInSeconds: expiresInSeconds ?? this.expiresInSeconds,
      devOtp: devOtp ?? this.devOtp,
      error: error,
    );
  }
}

final meetlyAuthRepoProvider = Provider<MeetlyAuthRepo>((ref) {
  return MeetlyAuthRepo(ref.read(apiClientProvider));
});

final meetlyAuthProvider =
    StateNotifierProvider<MeetlyAuthNotifier, MeetlyAuthState>((ref) {
  return MeetlyAuthNotifier(ref, ref.read(meetlyAuthRepoProvider));
});

class MeetlyAuthNotifier extends StateNotifier<MeetlyAuthState> {
  final Ref _ref;
  final MeetlyAuthRepo _repo;

  MeetlyAuthNotifier(this._ref, this._repo) : super(const MeetlyAuthState());

  Future<bool> sendOtp(String phone) async {
    final normalized = MeetlyAuthRepo.normalizeE164(phone);
    state = state.copyWith(
      isLoading: true,
      error: null,
      pendingPhone: normalized,
    );
    try {
      final result = await _repo.sendOtp(normalized);
      state = state.copyWith(
        isLoading: false,
        expiresInSeconds: result.expiresInSeconds,
        devOtp: result.devOtp,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  /// Verifies OTP and runs the post-auth routing gate:
  /// - `is_new_user == true` -> Onboarding (Step 2)
  /// - else `GET /profiles/me`: `is_onboarding_complete == false` -> Onboarding, else Home
  Future<AuthRouteTarget?> verifyOtp(
    String otp, {
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final session = await _repo.verifyOtp(
        phone: state.pendingPhone,
        otp: otp,
        password: password,
      );
      return await _completeSessionAndResolveRoute(session);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  /// Step 1B: Password login for existing users.
  Future<AuthRouteTarget?> loginWithPassword({
    required String phone,
    required String password,
  }) async {
    final normalized = MeetlyAuthRepo.normalizeE164(phone);
    state = state.copyWith(
      isLoading: true,
      error: null,
      pendingPhone: normalized,
    );
    try {
      final session = await _repo.loginWithPassword(
        phone: normalized,
        password: password,
      );
      return await _completeSessionAndResolveRoute(session);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  Future<AuthRouteTarget> _completeSessionAndResolveRoute(
    DummyAuthSession session,
  ) async {
    final storage = _ref.read(secureStorageProvider);
    await storage.saveToken(session.token);
    if (session.refreshToken.isNotEmpty) {
      await storage.saveRefreshToken(session.refreshToken);
    }

    if (Appconfig.useDummyData) {
      _ref.read(authStateProvider).updateStatus(true);
      state = state.copyWith(isLoading: false);
      return AuthRouteTarget.onboarding;
    }

    if (session.isNewUser) {
      _ref.read(authStateProvider).updateStatus(true);
      state = state.copyWith(isLoading: false);
      return AuthRouteTarget.onboarding;
    }

    try {
      final profile = await _ref.read(meetlyUserProvider.notifier).loadProfile();
      _ref.read(authStateProvider).updateStatus(true);
      state = state.copyWith(isLoading: false);
      final hasProfileData =
          profile.isOnboardingComplete && profile.firstName.isNotEmpty;
      return hasProfileData ? AuthRouteTarget.home : AuthRouteTarget.onboarding;
    } catch (_) {
      _ref.read(authStateProvider).updateStatus(true);
      state = state.copyWith(isLoading: false);
      return AuthRouteTarget.onboarding;
    }
  }

  Future<bool> loginAsDummyUser() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final session = await _repo.signInAsDummyUser();
      await _ref.read(secureStorageProvider).saveToken(session.token);
      _ref.read(authStateProvider).updateStatus(true);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _ref.read(secureStorageProvider).clearSession();
    _ref.read(meetlyUserProvider.notifier).resetDummyUser();
    await _ref.read(authStateProvider).logout();
  }
}
