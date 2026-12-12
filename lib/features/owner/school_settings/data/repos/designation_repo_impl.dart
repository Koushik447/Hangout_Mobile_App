import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/models/designation_model.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/i_repo/i_designation_repo.dart';

import '../../../../../core/helper/log.dart' show Log;
import '../datasources/designation_datasource.dart';

class DesignationRepoImpl implements IDesignationRepo{
  final DesignationDatasource datasource;
  DesignationRepoImpl(this.datasource);

  @override
  Future<ApiResponse<void>> createDesignation(Designation designation) async {
    try {
      final json = {
        'school': designation.schoolId,
        'department': designation.departmentId,
        'name': designation.name,
        'code': designation.code.toUpperCase(),
        'description': designation.description,
        'level': designation.level,
        'isTeachingStaff': designation.isTeachingStaff,
        'isDefault': designation.isDefault,
        'isActive': designation.isActive,
      };
      final response = await datasource.createDesignation(json);
      final responseData = response.data;
      if (responseData['status'] == true) {
        return ApiResponse.success(responseData);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to create designation');
      }
    } catch (e, s) {
      Log.e("createDesignation error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while creating designation");
    }
  }

  @override
  Future<ApiResponse<List<Designation>>> getDesignation(String schoolId) async{
    try{

      final response = await datasource.getDesignation(schoolId);
      final responseData = response.data;
      if(responseData["status"] != true){
        return ApiResponse.error(responseData["message"] ?? "Failed to fetch Designation data");
      }
      return ApiResponse.success(
          responseData,
        mapper: (data) => (data as List).map<Designation>((ele) => DesignationModel.fromJson(ele),).toList()

      );

    }catch(e,s){
      Log.e("getDesignation error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong\n can't fetch designation data");
    }
  }

}