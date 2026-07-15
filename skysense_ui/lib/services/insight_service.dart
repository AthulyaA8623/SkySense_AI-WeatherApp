import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Model for a single AI insight card
class ForecastInsight {
  final String title;
  final String subtitle;
  final String detail;

  const ForecastInsight({
    required this.title,
    required this.subtitle,
    required this.detail,
  });

  factory ForecastInsight.fromJson(Map<String, dynamic> json) {
    return ForecastInsight(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }

  static ForecastInsight loading(String title) =>
      ForecastInsight(title: title, subtitle: 'Loading...', detail: '');

  static ForecastInsight error(String title) =>
      ForecastInsight(title: title, subtitle: 'Unavailable', detail: 'Could not load insight.');
}

/// Bundle of all 4 forecast insight cards
class ForecastInsightsData {
  final ForecastInsight comfortScore;
  final ForecastInsight solarPotential;
  final ForecastInsight weatherEvent;
  final ForecastInsight uvAlert;

  const ForecastInsightsData({
    required this.comfortScore,
    required this.solarPotential,
    required this.weatherEvent,
    required this.uvAlert,
  });

  factory ForecastInsightsData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return ForecastInsightsData(
      comfortScore: ForecastInsight.fromJson(data['comfortScore'] as Map<String, dynamic>? ?? {}),
      solarPotential: ForecastInsight.fromJson(data['solarPotential'] as Map<String, dynamic>? ?? {}),
      weatherEvent: ForecastInsight.fromJson(data['weatherEvent'] as Map<String, dynamic>? ?? {}),
      uvAlert: ForecastInsight.fromJson(data['uvAlert'] as Map<String, dynamic>? ?? {}),
    );
  }

  static ForecastInsightsData loading() => ForecastInsightsData(
        comfortScore: ForecastInsight.loading('Comfort Score'),
        solarPotential: ForecastInsight.loading('Solar Potential'),
        weatherEvent: ForecastInsight.loading('Weather Event Tracker'),
        uvAlert: ForecastInsight.loading('UV Alert'),
      );

  static ForecastInsightsData error() => ForecastInsightsData(
        comfortScore: ForecastInsight.error('Comfort Score'),
        solarPotential: ForecastInsight.error('Solar Potential'),
        weatherEvent: ForecastInsight.error('Weather Event Tracker'),
        uvAlert: ForecastInsight.error('UV Alert'),
      );
}

/// Service to call the /api/v1/insights endpoint
class InsightService {
  static final InsightService _instance = InsightService._internal();
  factory InsightService() => _instance;

  late final Dio _dio;

  InsightService._internal() {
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

  Future<ForecastInsightsData> fetchInsights({
    required String location,
    required double tempC,
    required int humidity,
    required double uvIndex,
    required double windKph,
    required String conditionText,
    required int chanceOfRain,
    String? sunrise,
    String? sunset,
    double? feelsLikeC,
  }) async {
    try {
      final response = await _dio.post(
        '/insights',
        data: {
          'location': location,
          'tempC': tempC,
          'humidity': humidity,
          'uvIndex': uvIndex,
          'windKph': windKph,
          'conditionText': conditionText,
          'chanceOfRain': chanceOfRain,
          'sunrise': sunrise,
          'sunset': sunset,
          'feelsLikeC': feelsLikeC,
        },
      );
      return ForecastInsightsData.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      return ForecastInsightsData.error();
    }
  }
}
