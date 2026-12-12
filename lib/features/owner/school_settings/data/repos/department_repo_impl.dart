import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/datasources/department_remote_datasource.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/models/department_model.dart';

import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/department.dart';

import '../../../../../core/helper/log.dart';
import '../../domain/i_repo/department_repo.dart';

class DepartmentRepoImpl implements IDepartmentRepo {
  final DepartmentRemoteDatasource remoteDatasource;

  DepartmentRepoImpl(this.remoteDatasource);

  @override
  Future<ApiResponse<void>> createDepartment(Department department) async{
    try{
      final departmentJson = DepartmentModel.toJson(department);
      final response = await remoteDatasource.createDepartment(departmentJson);
      final responseData = response.data;
      if(responseData['status']){
        return ApiResponse.success(responseData['data']);
      }else{
        return ApiResponse.error(responseData['message']??'Unexpected error: Failed to create department');
      }

    }catch(e,s){
      return ApiResponse.error("Something went wrong while creating department");
    }
  }

  @override
  Future<ApiResponse<List<Department>>> getDepartment(String schoolId) async {
    try {
      final response = await remoteDatasource.getDepartment(schoolId);
      final responseData = response.data;
      if (responseData["status"] != true) {
        return ApiResponse.error(
          responseData["message"] ?? "Failed to fetch Department data",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) => (data as List)
            .map<Department>((item) => DepartmentModel.fromJson(item))
            .toList(),
      );
    } catch (e, s) {
      Log.e("getDepartment error", error: e, stackTrace: s);
      return ApiResponse.error(
        "Something went wrong\n can't fetch department data",
      );
    }
  }
}
