import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:acadion_mobile_app/core/api/api_client.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import '../models/standard_model.dart';
import '../repo/standard_repo.dart';

final standardRepoProvider = Provider<StandardRepo>((ref) {
  final dio = ref.watch(apiClientProvider);
  return StandardRepo(dio);
});

final standardsListProvider = FutureProvider<ApiResponse<List<StandardModel>>>((ref) async {
  final repo = ref.watch(standardRepoProvider);
  return await repo.getStandards();
});

class CreateStandardNotifier extends AsyncNotifier<StandardModel?> {
  @override
  FutureOr<StandardModel?> build() {
    return null;
  }

  Future<bool> createStandard(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final repo = ref.read(standardRepoProvider);
    final response = await repo.createStandard(data);
    if (response.success && response.data != null) {
      state = AsyncData(response.data);
      return true;
    } else {
      state = AsyncError(response.message, StackTrace.current);
      return false;
    }
  }
}

final createStandardProvider = AsyncNotifierProvider<CreateStandardNotifier, StandardModel?>(() {
  return CreateStandardNotifier();
});

