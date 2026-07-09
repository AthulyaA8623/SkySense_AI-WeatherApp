import 'package:dio/dio.dart';

/// Service that communicates with the SkySense backend chat API.
class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;

  late final Dio _dio;

  ChatService._internal() {
    _dio = Dio(
      BaseOptions(
        // For Android emulator use 10.0.2.2, for web/desktop use localhost
        baseUrl: 'http://localhost:3000/api/v1',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  /// Sends a user [message] to the backend and returns the AI reply text.
  /// Throws an exception with a user-friendly message on failure.
  Future<String> sendMessage(String message, {String? location, String? sessionId}) async {
    try {
      final response = await _dio.post(
        '/chat',
        data: {
          'message': message,
          'location': location,
          'sessionId': sessionId,
        },
      );

      // The backend returns: { success: true, data: { reply: "..." }, message: "..." }
      final data = response.data;
      if (data != null && data['success'] == true && data['data'] != null) {
        return data['data']['reply'] as String;
      }

      return 'Sorry, I received an unexpected response. Please try again.';
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return 'The server is taking too long to respond. Please try again.';
      }
      if (e.type == DioExceptionType.connectionError) {
        return 'Cannot connect to the SkySense server. Make sure the backend is running on port 3000.';
      }
      if (e.response != null) {
        final errorData = e.response?.data;
        if (errorData is Map && errorData['message'] != null) {
          return 'Error: ${errorData['message']}';
        }
      }
      return 'Something went wrong. Please try again later.';
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }
}
