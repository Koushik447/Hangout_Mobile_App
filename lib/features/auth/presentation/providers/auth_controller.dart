import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/auth_state_provider.dart';
import '../../di/auth_providers.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(() {
  return AuthController();
});

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Returns void, state starts as AsyncData(null)
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    state = const AsyncLoading();

    final registerUseCase = ref.read(registerOwnerUseCaseProvider);

    // AsyncValue.guard handles the try-catch and maps errors to the state
    state = await AsyncValue.guard(() => registerUseCase(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    ));
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();

    // Use the LoginUseCase we defined in the Domain layer
    final loginUseCase = ref.read(loginUseCaseProvider);

    // We execute the call and update the state
    final result = await AsyncValue.guard(
            () => loginUseCase.call(email: email, password: password)
    );

    // Since our UseCase returns an ApiResponse, we check for 'success'
    // to determine if we show an error or move forward.
    result.when(
      data: (response) {
        if (response.success) {
          ref.read(authStateProvider).updateStatus(true);
          state = const AsyncData(null);
        } else {
          // Mapping backend business errors to the UI state
          state = AsyncError(response.message, StackTrace.current);
        }
      },
      error: (err, stack) => state = AsyncError(err, stack),
      loading: () => state = const AsyncLoading(),
    );
  }
}