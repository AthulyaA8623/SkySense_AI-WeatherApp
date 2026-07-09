/// Application-wide constants
class AppConstants {
  AppConstants._();

  /// App name displayed in the UI
  static const String appName = 'SkySense AI';

  /// Default city for fallback
  static const String defaultCity = 'Chennai';

  /// Default country for fallback
  static const String defaultCountry = 'India';

  /// Minimum characters before triggering search
  static const int searchMinChars = 3;

  /// Debounce delay for search input (milliseconds)
  static const int searchDebounceMs = 400;

  /// SharedPreferences keys
  static const String prefKeyTempUnit = 'temp_unit';
  static const String prefKeyForecastInterval = 'forecast_interval';
  static const String prefKeyLastCity = 'last_city';
  static const String prefKeyLastLat = 'last_lat';
  static const String prefKeyLastLon = 'last_lon';
}
