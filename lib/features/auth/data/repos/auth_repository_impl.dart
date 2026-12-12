import 'package:acadion_mobile_app/core/storage/secure_storage.dart';
import 'package:acadion_mobile_app/features/owner/dashboard/domain/entities/owner_profile.dart';
import 'package:dio/dio.dart';

import '../../../../core/api/api_response.dart';
import '../../../../core/helper/log.dart';
import '../../../owner/dashboard/data/models/owner_profile_model.dart';
import '../../domain/i_repos/i_auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/owner_models.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final IAuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorageService;

  AuthRepositoryImpl(this._remoteDataSource, this._secureStorageService);

  @override
  Future<void> registerOwner({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    return await _remoteDataSource.registerOwner(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
  }

  @override
  Future<ApiResponse<OwnerModel>> login({required String email, required String password}) async {
    try {
      final response = await _remoteDataSource.login(email: email, password: password);
      final responseData = response.data;

      // 1. Business Logic: Check backend status flag
      if (responseData['status'] == true) {

        // 2. Token Persistence: Extract and save the JWT immediately
        final String? token = responseData['result']?[0]?['token'];
        if (token != null) {
          await _secureStorageService.saveToken(token);
          Log.i("Session established: Token saved.");
        }

        // 3. Data Mapping: Return the unified response with the mapped model
        return ApiResponse.success(
          responseData,
          mapper: (resultList) => OwnerModel.fromJson(resultList[0]),
        );
      }

      return ApiResponse.error(responseData['message'] ?? "Failed to login");

    } on DioException catch (e) {
      final msg = e.response?.data['message'] ?? 'Login failed';
      return ApiResponse.error(msg);
    } catch (e) {
      return ApiResponse.error("An unexpected error occurred: $e");
    }
  }

  @override
  Future<ApiResponse<OwnerProfile>> getMe() async {
    try {
      final response = await _remoteDataSource.getMe();
      final data = response.data;

      if (data['status'] == true) {
        // Your JSON has result as a list: "result": [{...}]
        return ApiResponse.success(
            data,
            mapper: (resultList) => OwnerProfileModel.fromJson(resultList[0])
        );
      }
      return ApiResponse.error(data['message'] ?? "Failed to fetch profile");
    } on DioException catch (e) {
      return ApiResponse.error(e.response?.data['message'] ?? "Connection Error");
    } catch (e) {
      return ApiResponse.error("Something went wrong: $e");
    }
  }


}