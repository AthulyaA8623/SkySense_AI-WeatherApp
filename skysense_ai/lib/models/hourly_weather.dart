/// Model for a single hour of forecast data from WeatherAPI
class HourlyWeatherModel {
  final String time;
  final double tempC;
  final double tempF;
  final String conditionText;
  final int conditionCode;
  final String conditionIcon;
  final int chanceOfRain;
  final int humidity;
  final double windKph;
  final double feelsLikeC;
  final int cloud;
  final double uvIndex;

  const HourlyWeatherModel({
    required this.time,
    required this.tempC,
    required this.tempF,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionIcon,
    required this.chanceOfRain,
    required this.humidity,
    required this.windKph,
    required this.feelsLikeC,
    required this.cloud,
    required this.uvIndex,
  });

  factory HourlyWeatherModel.fromJson(Map<String, dynamic> json) {
    final condition = json['condition'] as Map<String, dynamic>;
    return HourlyWeatherModel(
      time: json['time'] as String? ?? '',
      tempC: (json['temp_c'] as num?)?.toDouble() ?? 0.0,
      tempF: (json['temp_f'] as num?)?.toDouble() ?? 0.0,
      conditionText: condition['text'] as String? ?? '',
      conditionCode: condition['code'] as int? ?? 1000,
      conditionIcon: condition['icon'] as String? ?? '',
      chanceOfRain: json['chance_of_rain'] as int? ?? 0,
      humidity: json['humidity'] as int? ?? 0,
      windKph: (json['wind_kph'] as num?)?.toDouble() ?? 0.0,
      feelsLikeC: (json['feelslike_c'] as num?)?.toDouble() ?? 0.0,
      cloud: json['cloud'] as int? ?? 0,
      uvIndex: (json['uv'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Parses all hourly entries from a forecast day list
List<HourlyWeatherModel> parseHourlyForecast(List<dynamic> forecastDays) {
  final List<HourlyWeatherModel> hourly = [];
  for (final day in forecastDays) {
    final hours = day['hour'] as List<dynamic>? ?? [];
    for (final h in hours) {
      hourly.add(HourlyWeatherModel.fromJson(h as Map<String, dynamic>));
    }
  }
  return hourly;
}
