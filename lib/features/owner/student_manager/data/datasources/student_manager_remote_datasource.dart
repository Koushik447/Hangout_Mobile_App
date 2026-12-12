import 'package:acadion_mobile_app/core/api/endpoints.dart';
import 'package:acadion_mobile_app/core/helper/log.dart';
import 'package:dio/dio.dart';

abstract class IStudentManagerRemoteDatasource {
  Future<Response> createStudent(Map<String, dynamic> studentData);
}

class StudentManagerRemoteDatasource implements IStudentManagerRemoteDatasource {

  final Dio dio;

  StudentManagerRemoteDatasource(this.dio);

  @override
  Future<Response> createStudent(Map<String, dynamic> studentData) async {
    Log.i("Creating Student ~~~ $studentData", );
    return await dio.post(Endpoints.students, data: studentData);
  }
}