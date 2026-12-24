import 'package:dio/dio.dart';

/// Typed error mapped from the backend's `{"error": {code, message}}` shape
/// or from a transport failure.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.requestId,
    this.details,
  });

  final String code;
  final String message;
  final int? statusCode;
  final String? requestId;
  final Object? details;

  static const network = 'network_error';
  static const timeout = 'timeout';
  static const unknown = 'unknown_error';

  bool get isNetwork => code == network || code == timeout;
  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;
  bool get isNotFound => statusCode == 404;

  /// Builds an [ApiException] from any error a repository may see.
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) return ApiException.fromDio(error);
    return ApiException(code: unknown, message: error.toString());
  }

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          code: timeout,
          message: 'The server is taking too long. Check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          code: network,
          message: 'You appear to be offline. Check your connection and try again.',
        );
      default:
        break;
    }
    final response = e.response;
    if (response != null) {
      final parsed = ApiException.fromBody(response.data, response.statusCode);
      if (parsed != null) return parsed;
      return ApiException(
        code: 'http_${response.statusCode}',
        message: _fallbackMessage(response.statusCode),
        statusCode: response.statusCode,
      );
    }
    return const ApiException(
      code: network,
      message: 'Could not reach SmartBus. Please try again.',
    );
  }

  /// Parses the error envelope; returns null if [body] is not one.
  static ApiException? fromBody(Object? body, int? statusCode) {
    if (body is Map && body['error'] is Map) {
      final err = body['error'] as Map;
      return ApiException(
        code: (err['code'] ?? unknown).toString(),
        message: (err['message'] ?? 'Something went wrong.').toString(),
        statusCode: statusCode,
        requestId: err['request_id']?.toString(),
        details: err['details'],
      );
    }
    return null;
  }

  static String _fallbackMessage(int? status) {
    switch (status) {
      case 401:
        return 'Your session has expired. Please sign in again.';
      case 403:
        return 'You do not have access to this.';
      case 404:
        return 'Not found.';
      case 429:
        return 'Too many attempts. Wait a minute and try again.';
      case 502:
      case 503:
        return 'The service is temporarily unavailable.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}
