import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/core/helper/log.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/data/datasources/staff_manager_remote_datasource.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/data/models/staff_create_model.dart';

import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff_create.dart';

import '../../domain/i_repo/i_staff_manager_repo.dart';
import '../models/staff_model.dart';

class StaffManagerRepoImpl implements IStaffManagerRepo {
  final IStaffManagerRemoteDatasource remoteDatasource;

  StaffManagerRepoImpl(this.remoteDatasource);

  @override
  Future<ApiResponse<List<Staff>>> getStaffs(String schoolId) async {
    try {
      final response = await remoteDatasource.getStaffs(schoolId);
      final data = response.data;
      if (data['status']) {
        return ApiResponse.success(
          data,
          mapper: (resultList) => (resultList as List)
              .map((e) => StaffModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      } else {
        return ApiResponse.error(data['message'] ?? "Failed to fetch staffs");
      }
    } catch (e, s) {
      Log.e("e", stackTrace: s, error: e);
      rethrow;
    }
  }

  @override
  Future<ApiResponse<Staff>> createStaff(StaffCreateModel staff) async {
    try {
      final staffJson = staff.toJson();
      Log.i("create staff payload $staffJson");
      final response = await remoteDatasource.createStaff(staffJson);
      final data = response.data;
      if (data['status']) {
        return ApiResponse.success(
          data,
          mapper: (resultList) => StaffModel.fromJson(resultList[0]),
        );
      }
      return ApiResponse.error(data['message'] ?? "Failed to create staff");
    } catch (e, s) {
      Log.e("failed to create staff", stackTrace: s, error: e);
      return ApiResponse.error(
        details: null,
        "Bad Request! \nFailed to create staff",
        statusCode: 4000,
      );
    }
  }
}
