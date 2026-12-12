import '../../../../../core/api/api_response.dart';
import '../entities/school_metrics.dart';

abstract class IOwnerDashboardRepo {

  Future<ApiResponse<SchoolMetrics>> getDashboardMetrics(String schoolId);
}