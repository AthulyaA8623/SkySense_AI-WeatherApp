import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../constants/api_constants.dart';

/// Singleton Dio HTTP client configured for WeatherAPI
class DioClient {
  DioClient._();

  static Dio? _instance;

  /// Returns a configured Dio instance with base URL, timeouts, and API key interceptor
  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
        responseType: ResponseType.json,
      ),
    );

    // Automatically inject API key into every request
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';
          options.queryParameters['key'] = apiKey;
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );

    return dio;
  }

  /// Reset the instance (useful for testing)
  static void reset() {
    _instance?.close();
    _instance = null;
  }
}
