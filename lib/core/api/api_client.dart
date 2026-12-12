import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/appConfig.dart';
import '../helper/log.dart';
import '../providers/auth_state_provider.dart';
import '../storage/secure_storage.dart';
import 'endpoints.dart';

/// Exception thrown when the API returns `success: false` or an HTTP error.
class MeetlyApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const MeetlyApiException(
    this.message, {
    this.code,
    this.statusCode,
  });

  @override
  String toString() => message;
}

/// Unwraps `StandardResponse<T>` (`{ success, data, error, timestamp }`).
dynamic unwrapStandardResponse(Response<dynamic> response) {
  final body = response.data;
  if (body is Map<String, dynamic>) {
    final success = body['success'] as bool? ?? false;
    if (!success) {
      final err = body['error'];
      final message = (err is Map<String, dynamic> ? err['message'] : null)
              ?.toString() ??
          'Request failed';
      final code =
          (err is Map<String, dynamic> ? err['code'] : null)?.toString();
      throw MeetlyApiException(
        message,
        code: code,
        statusCode: response.statusCode,
      );
    }
    return body['data'];
  }
  return body;
}

String extractDioErrorMessage(DioException e) {
  final body = e.response?.data;
  if (body is Map<String, dynamic>) {
    final err = body['error'];
    if (err is Map<String, dynamic> && err['message'] != null) {
      return err['message'].toString();
    }
    if (body['message'] != null) {
      return body['message'].toString();
    }
    if (body['detail'] != null) {
      return body['detail'].toString();
    }
  }
  return e.message ?? 'Network error. Please try again.';
}

final apiClientProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: Appconfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final isPublic = options.extra['public'] == true;
        if (!isPublic) {
          final token = await secureStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        Log.i('Dio Request: ${options.method} ${options.baseUrl}${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        Log.i('Dio Response: ${response.statusCode}');
        Log.i('Dio Response Data: ${response.data}');
        return handler.next(response);
      },
      onError: (DioException e, handler) async {
        final status = e.response?.statusCode;
        final isPublic = e.requestOptions.extra['public'] == true;
        final alreadyRetried = e.requestOptions.extra['retried'] == true;

        if (status == 401 && !isPublic && !alreadyRetried) {
          final refreshToken = await secureStorage.getRefreshToken();
          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              final refreshDio = Dio(
                BaseOptions(
                  baseUrl: Appconfig.baseUrl,
                  headers: const {
                    'Content-Type': 'application/json',
                    'Accept': 'application/json',
                  },
                ),
              );
              final refreshRes = await refreshDio.post<dynamic>(
                Endpoints.refreshToken,
                data: {'refresh_token': refreshToken},
              );
              final data = unwrapStandardResponse(refreshRes);
              if (data is Map<String, dynamic>) {
                final newAccess = data['access_token']?.toString();
                final newRefresh = data['refresh_token']?.toString();
                if (newAccess != null && newAccess.isNotEmpty) {
                  await secureStorage.saveToken(newAccess);
                  if (newRefresh != null && newRefresh.isNotEmpty) {
                    await secureStorage.saveRefreshToken(newRefresh);
                  }
                  e.requestOptions.extra['retried'] = true;
                  e.requestOptions.headers['Authorization'] =
                      'Bearer $newAccess';
                  final retryRes = await dio.fetch<dynamic>(e.requestOptions);
                  return handler.resolve(retryRes);
                }
              }
            } catch (_) {
              // Refresh failed — clear session below.
            }
          }

          await secureStorage.clearSession();
          ref.read(authStateProvider).updateStatus(false);
        }

        return handler.next(e);
      },
    ),
  );

  return dio;
});
