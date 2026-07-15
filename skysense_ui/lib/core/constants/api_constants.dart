/// API configuration constants for WeatherAPI.com
class ApiConstants {
  ApiConstants._();

  /// WeatherAPI base URL
  static const String baseUrl = 'https://api.weatherapi.com/v1';

  /// Default number of forecast days
  static const int forecastDays = 7;

  /// Air quality data inclusion
  static const String aqi = 'yes';

  /// Alerts inclusion
  static const String alerts = 'no';

  /// Connection timeout in milliseconds
  static const int connectTimeout = 15000;

  /// Receive timeout in milliseconds
  static const int receiveTimeout = 15000;
}
