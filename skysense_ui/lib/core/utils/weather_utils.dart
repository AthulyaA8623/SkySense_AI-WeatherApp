import '../../providers/app_state_providers.dart';

/// Utility helpers for mapping WeatherAPI condition codes/text to app enums
class WeatherUtils {
  WeatherUtils._();

  /// Maps WeatherAPI condition code to a WeatherCondition enum
  static WeatherCondition mapConditionCode(int code) {
    // Sunny
    if (code == 1000) return WeatherCondition.sunny;
    // Partly cloudy / cloud variations
    if (code == 1003 || code == 1006) return WeatherCondition.partlyCloudy;
    if (code == 1009 || code == 1030) return WeatherCondition.cloudy;
    // Rain related codes (including drizzle)
    if ([1063, 1069, 1072, 1087, 1150, 1153, 1168, 1171, 1180, 1183, 1186, 1189, 1192, 1195, 1240, 1243, 1246].contains(code)) {
      return WeatherCondition.rainy;
    }
    // Snow related codes
    if ([1066, 1114, 1117, 1156, 1159, 1161, 1164, 1167, 1198, 1201, 1204, 1207, 1210, 1213, 1216, 1219, 1222, 1225, 1237, 1249, 1252, 1255, 1258, 1261, 1264].contains(code)) {
      return WeatherCondition.snowy;
    }
    // Thunderstorm codes
    if ([1273, 1276, 1279, 1282].contains(code)) {
      return WeatherCondition.thunderstorm;
    }
    // Default fallback
    return WeatherCondition.sunny;
  }

  /// Maps a WeatherAPI condition code to an emoji (supports night icons)
  static String getWeatherEmojiFromCode(int code, {bool isNight = false}) {
    final condition = mapConditionCode(code);
    switch (condition) {
      case WeatherCondition.sunny:
        return isNight ? '🌕' : '☀️';
      case WeatherCondition.partlyCloudy:
        return isNight ? '🌤' : '⛅';
      case WeatherCondition.cloudy:
        return isNight ? '☁️' : '🌥️';
      case WeatherCondition.rainy:
        return isNight ? '🌧️' : '🌦️';
      case WeatherCondition.snowy:
        return '❄️';
      case WeatherCondition.thunderstorm:
        return '⛈️';
    }
  }

  /// Maps condition text string to a WeatherCondition enum
  static WeatherCondition mapCondition(String conditionText) {
    final lower = conditionText.toLowerCase();
    if (lower.contains('thunder') || lower.contains('storm')) {
      return WeatherCondition.thunderstorm;
    }
    if (lower.contains('snow') || lower.contains('sleet') || lower.contains('blizzard') || lower.contains('ice')) {
      return WeatherCondition.snowy;
    }
    if (lower.contains('rain') || lower.contains('drizzle') || lower.contains('shower')) {
      return WeatherCondition.rainy;
    }
    if (lower.contains('partly')) {
      return WeatherCondition.partlyCloudy;
    }
    if (lower.contains('cloud') || lower.contains('overcast') || lower.contains('mist') || lower.contains('fog')) {
      return WeatherCondition.cloudy;
    }
    return WeatherCondition.sunny;
  }

  /// Gets a weather emoji from condition text (supports night icons)
  static String getWeatherEmoji(String conditionText, {bool isNight = false}) {
    final condition = mapCondition(conditionText);
    switch (condition) {
      case WeatherCondition.sunny:
        return isNight ? '🌕' : '☀️';
      case WeatherCondition.partlyCloudy:
        return isNight ? '🌤' : '⛅';
      case WeatherCondition.cloudy:
        return isNight ? '☁️' : '🌥️';
      case WeatherCondition.rainy:
        return isNight ? '🌧️' : '🌦️';
      case WeatherCondition.snowy:
        return '❄️';
      case WeatherCondition.thunderstorm:
        return '⛈️';
    }
  }

  /// Maps AQI numeric value to a human-readable status
  static String aqiToStatus(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  /// Maps US EPA index (1–6) from WeatherAPI to an approximate AQI value
  static int epaIndexToAqi(int epaIndex) {
    switch (epaIndex) {
      case 1:
        return 25;  // Good
      case 2:
        return 75;  // Moderate
      case 3:
        return 125; // Unhealthy for Sensitive Groups
      case 4:
        return 175; // Unhealthy
      case 5:
        return 250; // Very Unhealthy
      case 6:
        return 350; // Hazardous
      default:
        return 50;
    }
  }

  /// Returns a recommendation string based on AQI
  static String aqiRecommendation(int aqi) {
    if (aqi <= 50) {
      return 'Air quality is ideal for most individuals; enjoy your normal outdoor activities.';
    }
    if (aqi <= 100) {
      return 'Air quality is acceptable. Sensitive individuals should limit prolonged outdoor exposure.';
    }
    if (aqi <= 150) {
      return 'Sensitive groups may experience health effects. General public should reduce extended outdoor exertion.';
    }
    if (aqi <= 200) {
      return 'Health effects possible for everyone. Limit prolonged outdoor exertion.';
    }
    return 'Health alert: Stay indoors and keep windows closed.';
  }
}
