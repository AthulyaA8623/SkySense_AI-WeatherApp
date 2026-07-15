/// WeatherAPI endpoint paths
class Endpoints {
  Endpoints._();

  /// Current + forecast weather data
  /// Query params: key, q, days, aqi, alerts
  static const String forecast = '/forecast.json';

  /// Current weather only
  static const String current = '/current.json';

  /// Location search / autocomplete
  /// Query params: key, q
  static const String search = '/search.json';
}
