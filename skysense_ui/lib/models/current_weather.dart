/// Model for current weather data parsed from WeatherAPI forecast response
class CurrentWeatherModel {
  final String locationName;
  final String region;
  final String country;
  final double lat;
  final double lon;
  final String localtime;
  final double tempC;
  final double tempF;
  final double feelsLikeC;
  final double feelsLikeF;
  final String conditionText;
  final int conditionCode;
  final String conditionIcon;
  final int humidity;
  final double windKph;
  final int pressureMb;
  final double visibilityKm;
  final double uvIndex;
  final int cloud;

  // Air quality (nullable — only present if aqi=yes)
  final double? pm25;
  final double? pm10;
  final double? co;
  final double? no2;
  final double? o3;
  final int? usEpaIndex;

  const CurrentWeatherModel({
    required this.locationName,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    required this.localtime,
    required this.tempC,
    required this.tempF,
    required this.feelsLikeC,
    required this.feelsLikeF,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionIcon,
    required this.humidity,
    required this.windKph,
    required this.pressureMb,
    required this.visibilityKm,
    required this.uvIndex,
    required this.cloud,
    this.pm25,
    this.pm10,
    this.co,
    this.no2,
    this.o3,
    this.usEpaIndex,
  });

  factory CurrentWeatherModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final condition = current['condition'] as Map<String, dynamic>;
    final airQuality = current['air_quality'] as Map<String, dynamic>?;

    return CurrentWeatherModel(
      locationName: location['name'] as String? ?? '',
      region: location['region'] as String? ?? '',
      country: location['country'] as String? ?? '',
      lat: (location['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (location['lon'] as num?)?.toDouble() ?? 0.0,
      localtime: location['localtime'] as String? ?? '',
      tempC: (current['temp_c'] as num?)?.toDouble() ?? 0.0,
      tempF: (current['temp_f'] as num?)?.toDouble() ?? 0.0,
      feelsLikeC: (current['feelslike_c'] as num?)?.toDouble() ?? 0.0,
      feelsLikeF: (current['feelslike_f'] as num?)?.toDouble() ?? 0.0,
      conditionText: condition['text'] as String? ?? '',
      conditionCode: condition['code'] as int? ?? 1000,
      conditionIcon: condition['icon'] as String? ?? '',
      humidity: current['humidity'] as int? ?? 0,
      windKph: (current['wind_kph'] as num?)?.toDouble() ?? 0.0,
      pressureMb: (current['pressure_mb'] as num?)?.toInt() ?? 0,
      visibilityKm: (current['vis_km'] as num?)?.toDouble() ?? 0.0,
      uvIndex: (current['uv'] as num?)?.toDouble() ?? 0.0,
      cloud: current['cloud'] as int? ?? 0,
      pm25: (airQuality?['pm2_5'] as num?)?.toDouble(),
      pm10: (airQuality?['pm10'] as num?)?.toDouble(),
      co: (airQuality?['co'] as num?)?.toDouble(),
      no2: (airQuality?['no2'] as num?)?.toDouble(),
      o3: (airQuality?['o3'] as num?)?.toDouble(),
      usEpaIndex: airQuality?['us-epa-index'] as int?,
    );
  }
}
