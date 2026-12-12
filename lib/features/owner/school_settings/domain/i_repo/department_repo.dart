import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';

import '../../../../../core/api/api_response.dart';

abstract class IDepartmentRepo {
  Future<ApiResponse<List<Department>>> getDepartment(String schoolId);
  Future<ApiResponse<void>> createDepartment(Department department);
}