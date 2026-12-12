import 'package:acadion_mobile_app/core/api/api_response.dart';
import 'package:acadion_mobile_app/features/owner/dashboard/data/models/school_metrics_model.dart';

import '../../../../../core/helper/log.dart';
import '../../domain/entities/school_metrics.dart';
import '../../domain/i_repos/i_owner_dashboard_repo.dart';
import '../datasources/remote_datasource.dart';

class OwnerDashboardRepoImpl implements IOwnerDashboardRepo {
  final IOwnerDashboardRemoteDatasource _remoteDatasource;

  OwnerDashboardRepoImpl(this._remoteDatasource);

  @override
  Future<ApiResponse<SchoolMetrics>> getDashboardMetrics(
    String schoolId,
  ) async {
    try {
      final response = await _remoteDatasource.getDashboardMetrics(schoolId);
      final data = response.data;
      if (data['status']) {
        return ApiResponse.success(
          data,
          mapper: (resultList) => SchoolMetricsModel.fromJson(resultList[0]),
        );
      } else {
        return ApiResponse.error(data['message'] ?? "Failed to fetch metrics");
      }
    } catch (e, s) {
      Log.e("Failed to fetch metrics", error: e, stackTrace: s);
      rethrow;
    }
  }
}
