
import 'package:dio/dio.dart';

import '../../../../../core/api/endpoints.dart';
import '../../../../../core/helper/log.dart';

abstract class AcademicYearRemoteDatasource {
  Future<Response> createAcademicYear(Map<String, dynamic> academicYearJson);
  Future<Response> getAcademicYears();
}

class AcademicYearRemoteDatasourceImpl implements AcademicYearRemoteDatasource{
  final Dio _dio;
  AcademicYearRemoteDatasourceImpl(this._dio);
  @override
  Future<Response> createAcademicYear(Map<String, dynamic> academicYearJson) async {
    Log.d("createAcademicYear payload $academicYearJson");
    return await _dio.post(Endpoints.academicYears, data: academicYearJson);
  }

  @override
  Future<Response<dynamic>> getAcademicYears() async{
    return await _dio.get(Endpoints.academicYears);
  }
}