import 'package:dio/dio.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:acadion_mobile_app/core/helper/log.dart';
import '../models/subject_model.dart';

class SubjectRepo {
  final Dio _dio;

  SubjectRepo(this._dio);

  Future<ApiResponse<List<SubjectModel>>> getSubjects({String? schoolId}) async {
    try {
      Log.d("Fetching subjects...");
      final queryParams = <String, dynamic>{};
      if (schoolId != null && schoolId.isNotEmpty) {
        queryParams['schoolId'] = schoolId;
      }
      
      final response = await _dio.get(
        Endpoints.subjects,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to fetch subjects",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) {
          if (data is List) {
            return data.map((e) => SubjectModel.fromJson(e)).toList();
          }
          return <SubjectModel>[];
        },
      );
    } catch (e, s) {
      Log.e("getSubjects error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while fetching subjects");
    }
  }
  Future<ApiResponse<SubjectModel>> createSubject(Map<String, dynamic> data) async {
    try {
      Log.d("Creating subject...");
      final response = await _dio.post(Endpoints.subjects, data: data);

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to create subject",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) {
          if (data is List && data.isNotEmpty) {
            return SubjectModel.fromJson(data.first);
          }
          return SubjectModel.fromJson(data);
        },
      );
    } catch (e, s) {
      Log.e("createSubject error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while creating subject");
    }
  }
}
