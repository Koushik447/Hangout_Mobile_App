import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:dio/dio.dart';

class DesignationDatasource {
  final Dio dio;
  DesignationDatasource(this.dio);

  Future<Response> getDesignation(String schoolId)async{
    return await dio.get(Endpoints.designations, queryParameters: {"schoolId": schoolId});
  }

  Future<Response> createDesignation(Map<String, dynamic> json) async {
    return await dio.post(Endpoints.designations, data: json);
  }
}