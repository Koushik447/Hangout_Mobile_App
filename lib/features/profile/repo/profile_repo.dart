import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/config/appConfig.dart';
import '../models/meetly_user_model.dart';

final profileRepoProvider = Provider<ProfileRepo>((ref) {
  return ProfileRepo(ref.read(apiClientProvider));
});

/// Profile repository for Hangouts API v1 (Step 2).
class ProfileRepo {
  final Dio _dio;

  ProfileRepo(this._dio);

  Future<MeetlyUserModel> fetchCurrentUser() async {
    if (Appconfig.useDummyData) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      return MeetlyUserModel.dummy();
    }
    try {
      final response = await _dio.get<dynamic>(Endpoints.profileMe);
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return MeetlyUserModel.fromProfileJson(data);
      }
      return MeetlyUserModel.empty();
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// Uploads a local image via `POST /profiles/photos/presigned-url` + `PUT <upload_url>`.
  Future<MeetlyPhotoItem> uploadPhoto({
    required String localPath,
    required int order,
  }) async {
    final fileName = localPath.split(RegExp(r'[/\\]')).last;
    final isPng = fileName.toLowerCase().endsWith('.png');
    final contentType = isPng ? 'image/png' : 'image/jpeg';

    try {
      final presignRes = await _dio.post<dynamic>(
        Endpoints.photoPresignedUrl,
        data: {
          'file_name': fileName.isEmpty ? 'avatar.jpg' : fileName,
          'content_type': contentType,
        },
      );
      final data = unwrapStandardResponse(presignRes) as Map<String, dynamic>;
      final photoId = data['photo_id']?.toString() ?? '';
      final uploadUrl = data['upload_url']?.toString() ?? '';
      final finalCdnUrl = data['final_cdn_url']?.toString() ?? '';

      if (uploadUrl.isEmpty || finalCdnUrl.isEmpty) {
        throw const MeetlyApiException('Invalid presigned upload response.');
      }

      final isMockUpload = uploadUrl.contains('mock_sig');
      if (!kIsWeb && !isMockUpload) {
        final bytes = await File(localPath).readAsBytes();
        // Plain Dio without Authorization header for S3/presigned PUT
        final uploadDio = Dio();
        await uploadDio.put<dynamic>(
          uploadUrl,
          data: Stream.fromIterable([bytes]),
          options: Options(
            headers: {
              'Content-Type': contentType,
              'Content-Length': bytes.length,
            },
          ),
        );
      }

      return MeetlyPhotoItem(
        photoId: photoId,
        url: finalCdnUrl,
        thumbnailUrl: finalCdnUrl,
        order: order,
      );
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// Submits profile, location, and photos in one shot (`PATCH /profiles/me`).
  Future<MeetlyUserModel> submitProfileOnboarding({
    required String displayName,
    required String dateOfBirthUi,
    required String genderUi,
    required String interestedInUi,
    required String bio,
    required String city,
    required List<MeetlyPhotoItem> photos,
    double? longitude,
    double? latitude,
  }) async {
    final payload = <String, dynamic>{
      'display_name': displayName,
      'date_of_birth': _uiDobToIso(dateOfBirthUi),
      'gender': _uiGenderToApi(genderUi),
      'interested_in': _uiInterestedInToApi(interestedInUi),
      'bio': bio,
      if (city.isNotEmpty) 'city': city,
      if (longitude != null && latitude != null)
        'location': {
          'longitude': longitude,
          'latitude': latitude,
          if (city.isNotEmpty) 'city': city,
        },
      'photos': photos.map((p) => p.toJson()).toList(),
      'discovery_preferences': {
        'min_age': 21,
        'max_age': 32,
        'max_distance_km': 25,
        'pause_discovery': false,
        'incognito': false,
      },
    };

    try {
      final response = await _dio.patch<dynamic>(
        Endpoints.profileMe,
        data: payload,
      );
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return MeetlyUserModel.fromProfileJson(data);
      }
      return MeetlyUserModel.empty();
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// Optional location-only update (`POST /profiles/location`).
  Future<void> updateLocation({
    required double longitude,
    required double latitude,
    required String city,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        Endpoints.profileLocation,
        data: {
          'longitude': longitude,
          'latitude': latitude,
          'city': city,
        },
      );
      unwrapStandardResponse(response);
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  static String _uiDobToIso(String uiDob) {
    final parts = uiDob.split('/').map((s) => s.trim()).toList();
    if (parts.length == 3) {
      final dd = parts[0].padLeft(2, '0');
      final mm = parts[1].padLeft(2, '0');
      final yyyy = parts[2];
      return '$yyyy-$mm-$dd';
    }
    return uiDob.trim();
  }

  static String _uiGenderToApi(String uiGender) {
    switch (uiGender) {
      case 'Man':
        return 'man';
      case 'More options':
        return 'non_binary';
      case 'Woman':
      default:
        return 'woman';
    }
  }

  static List<String> _uiInterestedInToApi(String uiInterestedIn) {
    switch (uiInterestedIn) {
      case 'Women':
        return ['woman'];
      case 'Men':
        return ['man'];
      case 'Everyone':
        return ['woman', 'man', 'non_binary'];
      default:
        return ['man'];
    }
  }
}
