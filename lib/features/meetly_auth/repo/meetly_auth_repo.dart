import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/config/appConfig.dart';
import '../models/dummy_auth_session.dart';

/// Auth repository for Hangouts API v1 (Step 1: Request OTP, Verify OTP, Login).
class MeetlyAuthRepo {
  static const String dummyPhone = '+91 98765 43210';
  static const String dummyOtp = '482910';

  final Dio _dio;

  MeetlyAuthRepo(this._dio);

  /// Normalizes a phone string into E.164 format (e.g. `+919876543210`).
  static String normalizeE164(String raw) {
    var cleaned = raw.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.startsWith('+191') && cleaned.length == 14) {
      return '+91${cleaned.substring(4)}';
    }
    if (cleaned.startsWith('191') && cleaned.length == 13) {
      return '+91${cleaned.substring(3)}';
    }
    if (cleaned.startsWith('0') && cleaned.length == 11) {
      return '+91${cleaned.substring(1)}';
    }
    if (cleaned.startsWith('+')) return cleaned;
    if (cleaned.length == 10) return '+91$cleaned';
    return '+$cleaned';
  }

  /// Step 1A.1: `POST /api/v1/auth/request-otp`
  Future<OtpRequestResult> sendOtp(String phone) async {
    final e164Phone = normalizeE164(phone);
    if (Appconfig.useDummyData) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return const OtpRequestResult(
        message: 'OTP sent successfully',
        expiresInSeconds: 300,
        devOtp: dummyOtp,
      );
    }

    try {
      final response = await _dio.post<dynamic>(
        Endpoints.requestOtp,
        data: {'phone': e164Phone},
        options: Options(extra: {'public': true}),
      );
      final data = unwrapStandardResponse(response);
      if (data is Map<String, dynamic>) {
        return OtpRequestResult.fromJson(data);
      }
      return const OtpRequestResult(
        message: 'OTP sent successfully',
        expiresInSeconds: 300,
      );
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// Step 1A.2: `POST /api/v1/auth/verify-otp`
  Future<DummyAuthSession> verifyOtp({
    required String phone,
    required String otp,
    String? password,
    String consentVersion = 'v1.0',
  }) async {
    final e164Phone = normalizeE164(phone);
    if (Appconfig.useDummyData) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (otp.length != 6) {
        throw Exception('Please enter a 6-digit code (dummy: $dummyOtp)');
      }
      return DummyAuthSession(
        phone: e164Phone,
        token: 'dummy_meetly_token_${DateTime.now().millisecondsSinceEpoch}',
        isNewUser: false,
      );
    }

    try {
      final response = await _dio.post<dynamic>(
        Endpoints.verifyOtp,
        data: {
          'phone': e164Phone,
          'otp': otp,
          if (password != null && password.length >= 6) 'password': password,
          'consent_version': consentVersion,
        },
        options: Options(extra: {'public': true}),
      );
      final data = unwrapStandardResponse(response) as Map<String, dynamic>;
      return DummyAuthSession.fromTokenJson(phone: e164Phone, json: data);
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  /// Step 1B: `POST /api/v1/auth/login`
  Future<DummyAuthSession> loginWithPassword({
    required String phone,
    required String password,
  }) async {
    final e164Phone = normalizeE164(phone);
    try {
      final response = await _dio.post<dynamic>(
        Endpoints.authLogin,
        data: {
          'phone': e164Phone,
          'password': password,
        },
        options: Options(extra: {'public': true}),
      );
      final data = unwrapStandardResponse(response) as Map<String, dynamic>;
      return DummyAuthSession.fromTokenJson(phone: e164Phone, json: data);
    } on DioException catch (e) {
      throw MeetlyApiException(extractDioErrorMessage(e));
    }
  }

  Future<DummyAuthSession> signInAsDummyUser() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return const DummyAuthSession(
      phone: dummyPhone,
      token: 'dummy_meetly_token_demo',
      isNewUser: false,
    );
  }
}
