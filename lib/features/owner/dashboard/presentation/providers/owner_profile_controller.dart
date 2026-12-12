import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../auth/di/auth_providers.dart';
import '../../../../auth/domain/entities/owner.dart';
import '../../domain/entities/owner_profile.dart';
import '../../../../../core/api/api_response.dart';

// 1. Main Profile Provider (The Source of Truth)
final ownerProfileProvider = FutureProvider<ApiResponse<OwnerProfile>>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return await repo.getMe();
});

// 2. User Provider (Preserves Loading/Error/Data states)
final userProvider = Provider<AsyncValue<Owner>>((ref) {
  return ref.watch(ownerProfileProvider).whenData((response) {
    // If API success, return the user, else throw error/empty
    return response.data?.user ??
        (throw Exception("User data missing in profile"));
  });
});

// 3. Schools Provider (Tells you if list is loading, empty, or has data)
final schoolsProvider = Provider<AsyncValue<List<SchoolEntity>>>((ref) {
  return ref.watch(ownerProfileProvider).whenData((response) {
    // Returns the list (can be an empty list [])
    return response.data?.schools ?? [];
  });
});

// 4. Helper Provider: Explicitly check if "Truly Empty" (No Schools Registered)
final hasNoSchoolsProvider = Provider<AsyncValue<bool>>((ref) {
  return ref.watch(schoolsProvider).whenData((schools) => schools.isEmpty);
});