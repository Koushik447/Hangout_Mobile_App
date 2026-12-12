import '../../../../../core/api/api_response.dart';
import '../entities/role.dart';

abstract class IRoleRepo {
  Future<ApiResponse<List<Role>>> getRoles(String schoolId);
}
