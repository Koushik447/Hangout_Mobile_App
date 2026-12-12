import 'package:dio/dio.dart';

import '../../../../../core/api/endpoints.dart';

abstract class DepartmentRemoteDatasource {
  Future<Response> getDepartment(String schoolId);
  Future<Response> createDepartment(Map<String, dynamic> departmentJson);
}

class DepartmentRemoteDatasourceImpl implements DepartmentRemoteDatasource{
  final Dio _dio;
  DepartmentRemoteDatasourceImpl(this._dio);
  @override
  Future<Response> getDepartment(String schoolId) async{
    return await _dio.get(Endpoints.departments);
  }
  @override
  Future<Response> createDepartment(Map<String, dynamic> departmentJson) async{
    return await _dio.post(Endpoints.departments, data: departmentJson);
  }
}