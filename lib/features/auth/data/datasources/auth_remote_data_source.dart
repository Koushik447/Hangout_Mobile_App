import 'package:acadion_mobile_app/core/helper/log.dart';
import 'package:dio/dio.dart';

import '../../../../core/api/endpoints.dart';

abstract class IAuthRemoteDataSource {
  Future<void> registerOwner({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  });

  Future<Response> login({required String email, required String password});

  Future<Response> getMe();
}

class AuthRemoteDataSourceImpl implements IAuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<void> registerOwner({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {

      Log.i("Registering Owner: $firstName $lastName");

      // Endpoint from your Postman collection
      await _dio.post(Endpoints.registerOwner, data: {
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "phoneNumber": phoneNumber,
        "password": password
      });
    } on DioException catch (e, s) {
      Log.e("Registration failed", error: e, stackTrace: s);
      throw e.response?.data['message'] ?? 'Registration failed';
    }
  }

  @override
  Future<Response> login({required String email, required String password}) async{
    try{

      Log.i("Login req sending");

      final response = await _dio.post(Endpoints.login, data: {
        "email": email,
        "password": password
      });

      return response;

    } on DioException catch (e, s) {
      Log.e("Login failed", error: e, stackTrace: s);
      rethrow;
    }
  }

  @override
  Future<Response<dynamic>> getMe() async{
   try{
     final response = await _dio.get(Endpoints.getMe);
     return response;
   } catch(e,s){
     Log.e("Failed to fetch profile" , error: e, stackTrace: s);
     rethrow;
   }
  }


}
