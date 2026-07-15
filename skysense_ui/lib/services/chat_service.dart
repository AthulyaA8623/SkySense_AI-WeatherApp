import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Service that communicates with the SkySense backend chat API.
class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;

  late final Dio _dio;

  ChatService._internal() {
    String baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api/v1';
    if (kIsWeb) {
      final host = Uri.base.host;
      baseUrl = 'http://$host:3000/api/v1';
    }
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 90),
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

  /// Sends raw audio bytes to the backend for transcription.
  /// Works on both web and native (no file I/O required).
  Future<String?> transcribeAudioBytes(Uint8List bytes, String mimeType) async {
    try {
      final isM4a = mimeType.contains('mp4') || mimeType.contains('m4a');
      final extension = isM4a ? 'm4a' : 'ogg';
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: 'audio.$extension',
          contentType: DioMediaType.parse(mimeType),
        ),
      });
      final response = await _dio.post(
        '/transcribe',
        data: formData,
      );

      final data = response.data;
      if (data != null && data['transcription'] != null) {
        return data['transcription'] as String;
      } else if (data != null && data['data'] != null && data['data']['transcription'] != null) {
        return data['data']['transcription'] as String;
      }
      return null;
    } catch (e) {
      debugPrint('Transcription error: $e');
      return null;
    }
  }
}
