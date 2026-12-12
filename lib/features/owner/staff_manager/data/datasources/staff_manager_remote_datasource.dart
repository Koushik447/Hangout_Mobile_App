import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:dio/dio.dart';

abstract class IStaffManagerRemoteDatasource {
  Future<Response> getStaffs(String schoolId);
  Future<Response> createStaff(Map<String, dynamic> staffJson);
}

class StaffManagerRemoteDatasource implements IStaffManagerRemoteDatasource{

  final Dio _dio;

  StaffManagerRemoteDatasource(this._dio);

  @override
  Future<Response> getStaffs(String schoolId) async {
    return await _dio.get(Endpoints.getStaffs, );
  }

  @override
  Future<Response<dynamic>> createStaff(Map<String, dynamic> staffJson) {
    return _dio.post(Endpoints.createStaff, data: staffJson);
  }


}