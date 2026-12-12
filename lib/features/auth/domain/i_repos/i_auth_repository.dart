

import '../../../../core/api/api_response.dart';
import '../../../owner/dashboard/domain/entities/owner_profile.dart';
import '../entities/owner.dart';

abstract class IAuthRepository {
  Future<void> registerOwner({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  });

  Future<ApiResponse<Owner>> login({required String email, required String password});

  Future<ApiResponse<OwnerProfile>> getMe();
}