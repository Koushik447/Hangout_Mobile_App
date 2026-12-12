import 'package:dio/dio.dart';

abstract class IOwnerDashboardRemoteDatasource {
  Future<Response> getDashboardMetrics(String schoolId);
}

class OwnerDashboardRemoteDatasource implements IOwnerDashboardRemoteDatasource {

  final Dio dio;

  OwnerDashboardRemoteDatasource(this.dio);
  @override
  Future<Response> getDashboardMetrics(String schoolId) async {
    return await dio.get(
      '/dashboard/owner',
      queryParameters: {'schoolId': schoolId}, // Many multi-tenant APIs require this
    );
  }
}