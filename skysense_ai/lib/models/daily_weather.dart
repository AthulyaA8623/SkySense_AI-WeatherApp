/// Model for a single day of forecast data from WeatherAPI
class DailyWeatherModel {
  final String date;
  final double maxTempC;
  final double maxTempF;
  final double minTempC;
  final double minTempF;
  final double avgTempC;
  final String conditionText;
  final int conditionCode;
  final String conditionIcon;
  final int chanceOfRain;
  final double maxWindKph;
  final int avgHumidity;
  final double uvIndex;
  final String sunrise;
  final String sunset;

  const DailyWeatherModel({
    required this.date,
    required this.maxTempC,
    required this.maxTempF,
    required this.minTempC,
    required this.minTempF,
    required this.avgTempC,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionIcon,
    required this.chanceOfRain,
    required this.maxWindKph,
    required this.avgHumidity,
    required this.uvIndex,
    required this.sunrise,
    required this.sunset,
  });

  factory DailyWeatherModel.fromJson(Map<String, dynamic> json) {
    final day = json['day'] as Map<String, dynamic>;
    final condition = day['condition'] as Map<String, dynamic>;
    final astro = json['astro'] as Map<String, dynamic>;

    return DailyWeatherModel(
      date: json['date'] as String? ?? '',
      maxTempC: (day['maxtemp_c'] as num?)?.toDouble() ?? 0.0,
      maxTempF: (day['maxtemp_f'] as num?)?.toDouble() ?? 0.0,
      minTempC: (day['mintemp_c'] as num?)?.toDouble() ?? 0.0,
      minTempF: (day['mintemp_f'] as num?)?.toDouble() ?? 0.0,
      avgTempC: (day['avgtemp_c'] as num?)?.toDouble() ?? 0.0,
      conditionText: condition['text'] as String? ?? '',
      conditionCode: condition['code'] as int? ?? 1000,
      conditionIcon: condition['icon'] as String? ?? '',
      chanceOfRain: day['daily_chance_of_rain'] as int? ?? 0,
      maxWindKph: (day['maxwind_kph'] as num?)?.toDouble() ?? 0.0,
      avgHumidity: (day['avghumidity'] as num?)?.toInt() ?? 0,
      uvIndex: (day['uv'] as num?)?.toDouble() ?? 0.0,
      sunrise: astro['sunrise'] as String? ?? '',
      sunset: astro['sunset'] as String? ?? '',
    );
  }
}

/// Parses the forecastday list into DailyWeatherModel list
List<DailyWeatherModel> parseDailyForecast(List<dynamic> forecastDays) {
  return forecastDays
      .map((d) => DailyWeatherModel.fromJson(d as Map<String, dynamic>))
      .toList();
}
