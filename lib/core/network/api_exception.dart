import 'package:dio/dio.dart';

/// Failure with a message that is ready to show to the user.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    if (error.type == DioExceptionType.receiveTimeout) {
      return const ApiException(
        'The server is taking too long, it may be starting up. '
        'Try again in a minute.',
      );
    }
    if (response == null) {
      return const ApiException(
        "Couldn't reach the server. Check your connection and try again.",
      );
    }

    final body = response.data;
    final message = body is Map ? body['message'] : null;
    return ApiException(
      message is String && message.isNotEmpty
          ? message
          : 'Something went wrong. Try again.',
      statusCode: response.statusCode,
    );
  }

  final String message;
  final int? statusCode;

  /// No usable answer arrived, so the server may still have done the work.
  bool get isOutcomeUnknown => statusCode == null;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
