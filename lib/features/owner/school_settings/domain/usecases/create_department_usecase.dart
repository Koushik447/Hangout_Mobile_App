import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/department_repo.dart';

class CreateDepartmentUsecase {
  IDepartmentRepo departmentRepo;

  CreateDepartmentUsecase(this.departmentRepo);

  Future<ApiResponse<void>> call(Department department){
    return departmentRepo.createDepartment(department);
  }
}