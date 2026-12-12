import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/role.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_role_repo.dart';

class GetRolesUsecase {
  final IRoleRepo roleRepo;
  GetRolesUsecase(this.roleRepo);

  Future<ApiResponse<List<Role>>> call(String schoolId) {
    return roleRepo.getRoles(schoolId);
  }
}
