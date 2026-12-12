class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int? statusCode;
  final Map<String, dynamic>? details;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
    this.details,
  });

  factory ApiResponse.success(
      dynamic responseData, {
        T Function(dynamic json)? mapper,
      }) {
    final result = responseData['result'];

    return ApiResponse<T>(
      success: true,
      message: responseData['message'] ?? 'Success',
      data: result != null && mapper != null
          ? mapper(result)
          : null,
      details: responseData['details'],
    );
  }

  factory ApiResponse.error(
      String message, {
        int? statusCode,
        Map<String, dynamic>? details,
      }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      statusCode: statusCode,
      details: details,
    );
  }
}