import 'package:acadion_mobile_app/features/owner/staff_manager/domain/i_repo/i_staff_manager_repo.dart';

import '../../../../../core/api/api_response.dart';
import '../../data/models/staff_create_model.dart';
import '../entities/staff.dart';

class GetStaffUsecase {
  final IStaffManagerRepo repository;

  GetStaffUsecase(this.repository);
  Future<ApiResponse<List<Staff>>> call(String schoolId) async {
    return await repository.getStaffs(schoolId);
  }
}

class CreateStaffUsecase {
  final IStaffManagerRepo repository;
  CreateStaffUsecase(this.repository);
  Future<ApiResponse<Staff>> call(StaffCreateModel staff) async {
    return await repository.createStaff(staff);
  }
}