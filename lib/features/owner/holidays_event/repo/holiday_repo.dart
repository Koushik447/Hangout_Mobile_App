import 'package:dio/dio.dart';
import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:acadion_mobile_app/core/helper/log.dart';
import '../model/holiday_model.dart';

class HolidayRepo {
  final Dio _dio;

  HolidayRepo(this._dio);

  Future<ApiResponse<HolidayResult>> getHolidays({
    String? academicYearId,
    String? type,
    String? name,
    String? applicableTo,
    String? fromDate,
    String? toDate,
    bool? isRecurring,
    int? month,
    int? year,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'limit': limit,
      };

      if (academicYearId != null && academicYearId.isNotEmpty) {
        queryParams['academicYearId'] = academicYearId;
      }
      if (type != null && type.isNotEmpty && type != 'ALL') {
        queryParams['type'] = type;
      }
      if (name != null && name.isNotEmpty) {
        queryParams['name'] = name;
      }
      if (applicableTo != null && applicableTo.isNotEmpty && applicableTo != 'ALL') {
        queryParams['applicableTo'] = applicableTo;
      }
      if (fromDate != null && fromDate.isNotEmpty) {
        queryParams['fromDate'] = fromDate;
      }
      if (toDate != null && toDate.isNotEmpty) {
        queryParams['toDate'] = toDate;
      }
      if (isRecurring != null) {
        queryParams['isRecurring'] = isRecurring.toString();
      }
      if (month != null) {
        queryParams['month'] = month;
      }
      if (year != null) {
        queryParams['year'] = year;
      }

      Log.d("Fetching holidays with query parameters: $queryParams");
      final response = await _dio.get(
        Endpoints.holidays,
        queryParameters: queryParams,
      );

      final responseData = response.data;
      if (responseData == null) {
        return ApiResponse.error("No response from server");
      }

      if (responseData['status'] != true) {
        return ApiResponse.error(
          responseData['message'] ?? "Failed to fetch holidays",
        );
      }

      return ApiResponse.success(
        responseData,
        mapper: (data) {
          if (data is List && data.isNotEmpty) {
            return HolidayResult.fromJson(data.first);
          }
          return HolidayResult(
            holidays: [],
            pagination: Pagination(total: 0, page: page, limit: limit, pages: 1),
          );
        },
      );
    } catch (e, s) {
      Log.e("getHolidays error", error: e, stackTrace: s);
      return ApiResponse.error("Something went wrong while fetching holidays");
    }
  }
}
