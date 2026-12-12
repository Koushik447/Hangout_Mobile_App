import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/data/datasources/academic_year_remote_datasource.dart';

import 'package:acadion_mobile_app/features/owner/school_settings/data/models/create_academic_year_model.dart';

import '../../../../../core/helper/log.dart';
import '../../domain/entities/create_academic_year.dart';
import '../../domain/i_repo/i_academic_year_repo.dart';

class AcademicYearRepoImpl implements IAcademicYearRepo {
  final AcademicYearRemoteDatasource remoteDatasource;
  AcademicYearRepoImpl(this.remoteDatasource);

  @override
  Future<ApiResponse<void>> createAcademicYear(
    AcademicYear academicYear,
  ) async {
    try {
      final academicYearModel = AcademicYearModel.fromEntity(academicYear);
      final response = await remoteDatasource.createAcademicYear(
        academicYearModel.toJson(),
      );
      final responseData = response.data;
      Log.i("api response################ $responseData");
      if (responseData['status']) {
        return ApiResponse.success(responseData);
      } else {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to create academic year",
        );
      }
    } catch (e, s) {
      Log.e("createAcademicYear error", error: e, stackTrace: s);

      return ApiResponse.error("Something went wrong");
    }
  }

  @override
  Future<ApiResponse<List<AcademicYear>>> getAcademicYears() async {
    try {
      final response = await remoteDatasource.getAcademicYears();

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to fetch academic years",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) => (data as List)
            .map<AcademicYear>((item) => AcademicYearModel.fromJson(item))
            .toList(),
      );
    } catch (e, s) {
      Log.e("getAcademicYears error", error: e, stackTrace: s);

      return ApiResponse.error("Something went wrong");
    }
  }
}
