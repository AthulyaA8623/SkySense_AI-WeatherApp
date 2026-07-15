import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/constants/endpoints.dart';
import '../core/network/dio_client.dart';
import '../core/network/network_exceptions.dart';
import '../models/current_weather.dart';
import '../models/hourly_weather.dart';
import '../models/daily_weather.dart';
import '../models/location_model.dart';

/// Service class for all WeatherAPI HTTP calls
class WeatherService {
  final Dio _dio;

  WeatherService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  /// Fetch forecast data (current + hourly + daily + AQI)
  /// [query] can be city name, "lat,lon", or postal code
  Future<WeatherApiResponse> fetchForecast(String query) async {
    try {
      final response = await _dio.get(
        Endpoints.forecast,
        queryParameters: {
          'q': query,
          'days': ApiConstants.forecastDays,
          'aqi': ApiConstants.aqi,
          'alerts': ApiConstants.alerts,
        },
      );

      final data = response.data as Map<String, dynamic>;
      final forecastDays = (data['forecast']?['forecastday'] as List<dynamic>?) ?? [];

      return WeatherApiResponse(
        current: CurrentWeatherModel.fromJson(data),
        hourly: parseHourlyForecast(forecastDays),
        daily: parseDailyForecast(forecastDays),
      );
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    }
  }

  /// Fetch search/autocomplete suggestions
  Future<List<LocationModel>> searchLocations(String query) async {
    try {
      final response = await _dio.get(
        Endpoints.search,
        queryParameters: {'q': query},
      );

      final data = response.data as List<dynamic>;
      return parseLocationResults(data);
    } on DioException catch (e) {
      throw NetworkException.fromDioException(e);
    }
  }
}

/// Bundled response from the forecast API
class WeatherApiResponse {
  final CurrentWeatherModel current;
  final List<HourlyWeatherModel> hourly;
  final List<DailyWeatherModel> daily;

  const WeatherApiResponse({
    required this.current,
    required this.hourly,
    required this.daily,
  });
}
