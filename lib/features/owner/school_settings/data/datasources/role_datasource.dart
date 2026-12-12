import 'package:dio/dio.dart';
import '../../../../../core/api/endpoints.dart';

class RoleDatasource {
  final Dio dio;
  RoleDatasource(this.dio);

  Future<Response> getRoles(String schoolId) async {
    return await dio.get(Endpoints.roles, queryParameters: {"schoolId": schoolId});
  }
}
