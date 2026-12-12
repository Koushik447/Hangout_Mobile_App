import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/department_repo.dart';

class GetDepartmentUsecase {
  final IDepartmentRepo repo;
  GetDepartmentUsecase(this.repo);
  Future<ApiResponse<List<Department>>> call(String schoolId) async{
    return repo.getDepartment(schoolId);
  }
}