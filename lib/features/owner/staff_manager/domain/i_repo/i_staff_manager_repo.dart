import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/data/models/staff_create_model.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff.dart';

abstract class IStaffManagerRepo {
  Future<ApiResponse<List<Staff>>> getStaffs(String schoolId);
  Future<ApiResponse<Staff>> createStaff(StaffCreateModel staff);
}