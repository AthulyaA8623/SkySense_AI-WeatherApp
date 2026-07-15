import 'package:dio/dio.dart';

/// Custom exception wrapper for network errors
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  const NetworkException({required this.message, this.statusCode});

  /// Converts a DioException into a user-friendly NetworkException
  factory NetworkException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkException(
          message: 'Connection timed out. Please check your internet connection.',
        );
      case DioExceptionType.sendTimeout:
        return const NetworkException(
          message: 'Request timed out while sending data.',
        );
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
          message: 'Server took too long to respond. Please try again.',
        );
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = _getMessageFromStatusCode(statusCode);
        return NetworkException(message: message, statusCode: statusCode);
      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request was cancelled.');
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please check your network.',
        );
      default:
        return const NetworkException(
          message: 'An unexpected error occurred. Please try again.',
        );
    }
  }

  static String _getMessageFromStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your search query.';
      case 401:
        return 'API key is invalid or expired.';
      case 403:
        return 'API key does not have access to this resource.';
      case 404:
        return 'Location not found. Please try a different search.';
      case 429:
        return 'Too many requests. Please wait a moment.';
      case 500:
      case 502:
      case 503:
        return 'Weather service is temporarily unavailable.';
      default:
        return 'Something went wrong (Error $statusCode).';
    }
  }

  @override
  String toString() => 'NetworkException: $message (code: $statusCode)';
}
