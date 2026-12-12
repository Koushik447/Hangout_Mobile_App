import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/core/helper/log.dart' show Log;
import 'package:acadion_mobile_app/features/owner/school_settings/data/datasources/role_datasource.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/models/role_model.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/role.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_role_repo.dart';

class RoleRepoImpl implements IRoleRepo {
  final RoleDatasource datasource;
  RoleRepoImpl(this.datasource);

  @override
  Future<ApiResponse<List<Role>>> getRoles(String schoolId) async {
    try {
      final response = await datasource.getRoles(schoolId);
      final responseData = response.data;
      if (responseData["status"] != true) {
        return ApiResponse.error(responseData["message"] ?? "Failed to fetch Role data");
      }
      return ApiResponse.success(
        responseData,
        mapper: (data) => (data as List).map<Role>((ele) => RoleModel.fromJson(ele)).toList(),
      );
    } catch (e, s) {
      Log.e("getRoles error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong\n can't fetch roles data");
    }
  }
}
