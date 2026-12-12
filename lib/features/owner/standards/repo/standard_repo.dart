import 'package:dio/dio.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:acadion_mobile_app/core/helper/log.dart';
import '../models/standard_model.dart';

class StandardRepo {
  final Dio _dio;

  StandardRepo(this._dio);

  Future<ApiResponse<List<StandardModel>>> getStandards() async {
    try {
      Log.d("Fetching standards...");
      final response = await _dio.get(Endpoints.standards);

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to fetch standards",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) {
          if (data is List) {
            return data.map((e) => StandardModel.fromJson(e)).toList();
          }
          return <StandardModel>[];
        },
      );
    } catch (e, s) {
      Log.e("getStandards error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while fetching standards");
    }
  }

  Future<ApiResponse<StandardModel>> createStandard(Map<String, dynamic> data) async {
    try {
      Log.d("Creating standard...");
      final response = await _dio.post(Endpoints.standards, data: data);

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to create standard",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) => StandardModel.fromJson(data),
      );
    } catch (e, s) {
      Log.e("createStandard error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while creating standard");
    }
  }
}

