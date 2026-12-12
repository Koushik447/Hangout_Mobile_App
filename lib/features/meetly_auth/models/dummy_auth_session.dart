class OtpRequestResult {
  final String message;
  final int expiresInSeconds;
  final String? devOtp;

  const OtpRequestResult({
    required this.message,
    required this.expiresInSeconds,
    this.devOtp,
  });

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) {
    return OtpRequestResult(
      message: json['message']?.toString() ?? 'OTP sent successfully',
      expiresInSeconds: (json['expires_in_seconds'] as num?)?.toInt() ?? 300,
      devOtp: json['dev_otp']?.toString(),
    );
  }
}

class DummyAuthSession {
  final String phone;
  final String token;
  final String refreshToken;
  final String userId;
  final String status;
  final bool isNewUser;

  const DummyAuthSession({
    required this.phone,
    required this.token,
    this.refreshToken = '',
    this.userId = '',
    this.status = 'active',
    this.isNewUser = false,
  });

  factory DummyAuthSession.fromTokenJson({
    required String phone,
    required Map<String, dynamic> json,
  }) {
    return DummyAuthSession(
      phone: phone,
      token: json['access_token']?.toString() ?? '',
      refreshToken: json['refresh_token']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      isNewUser: json['is_new_user'] as bool? ?? false,
    );
  }
}
