import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../models/interests_models.dart';

final interestsRepoProvider = Provider<InterestsRepo>((ref) {
  return InterestsRepo(ref.read(apiClientProvider));
});

class InterestsRepo {
  final Dio _dio;

  InterestsRepo(this._dio);

  /// 1. `GET /api/v1/interests/catalog?search=...`
  Future<InterestsCatalogModel> fetchCatalog({String? search}) async {
    final trimmed = search?.trim() ?? '';
    final bounded = trimmed.length > 60 ? trimmed.substring(0, 60) : trimmed;

    try {
      final response = await _dio.get<dynamic>(
        Endpoints.interestsCatalog,
        queryParameters: bounded.isNotEmpty ? {'search': bounded} : null,
        options: Options(extra: {'public': true}),
      );
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return InterestsCatalogModel.fromJson(data);
      }
      return const InterestsCatalogModel();
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// 2. `PUT /api/v1/users/me/interests`
  Future<UserInterestsModel> saveMyInterests(UserInterestsModel model) async {
    try {
      final response = await _dio.put<dynamic>(
        Endpoints.myInterests,
        data: model.toJson(),
      );
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return UserInterestsModel.fromJson(data);
      }
      return model;
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// 3a. `GET /api/v1/users/me/interests`
  Future<UserInterestsModel> fetchMyInterests() async {
    try {
      final response = await _dio.get<dynamic>(Endpoints.myInterests);
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return UserInterestsModel.fromJson(data);
      }
      return const UserInterestsModel();
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// 3b. `PATCH /api/v1/users/me/interests/visibility`
  Future<InterestVisibilityModel> updateVisibility(
    InterestVisibilityModel visibility,
  ) async {
    try {
      final response = await _dio.patch<dynamic>(
        Endpoints.myInterestsVisibility,
        data: visibility.toJson(),
      );
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return InterestVisibilityModel.fromJson(data);
      }
      return visibility;
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// 3c. `POST /api/v1/interests/suggestions`
  Future<void> suggestInterest({
    required String suggestedLabel,
    required String categoryId,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        Endpoints.interestSuggestions,
        data: {
          'suggested_label': suggestedLabel.trim(),
          'category_id': categoryId,
        },
      );
      unwrapStandardResponse(response);
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// 3d. `DELETE /api/v1/users/me/interests`
  Future<void> clearMyInterests() async {
    try {
      final response = await _dio.delete<dynamic>(Endpoints.myInterests);
      unwrapStandardResponse(response);
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }
}
