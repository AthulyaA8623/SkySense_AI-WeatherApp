export 'settings_provider.dart';
export 'weather_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hourly_weather.dart';
import '../models/daily_weather.dart';

// ── Navigation Index Notifier (Riverpod 3 compatible) ───────────────────────
// 5 tabs: Home, Forecast, Environment, AI Bot, Settings
class NavigationIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void selectIndex(int val) {
    state = val;
  }
}

final navigationIndexProvider = NotifierProvider<NavigationIndexNotifier, int>(() {
  return NavigationIndexNotifier();
});

// ── Weather State Data Structures ───────────────────────────────────────────


enum WeatherCondition {
  sunny,
  partlyCloudy,
  rainy,
  cloudy,
  snowy,
  thunderstorm,
}

class WeatherState {
  final WeatherCondition condition;
  final String location;
  final String stateName;
  final String country;
  final String date;
  final double temp;
  final String conditionText;
  final double feelsLike;
  final double tempMax;
  final double tempMin;
  final String airQuality;
  final int humidity;
  final int windSpeed;
  final int uvIndex;
  final int pressure;
  final int visibility;
  final String sunrise;
  final String sunset;
  final bool isLoading;
  
  final List<HourlyWeatherModel> hourly;
  final List<DailyWeatherModel> daily;

  WeatherState({
    required this.condition,
    required this.location,
    required this.stateName,
    required this.country,
    required this.date,
    required this.temp,
    required this.conditionText,
    required this.feelsLike,
    required this.tempMax,
    required this.tempMin,
    required this.airQuality,
    required this.humidity,
    required this.windSpeed,
    required this.uvIndex,
    required this.pressure,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    this.isLoading = false,
    this.hourly = const [],
    this.daily = const [],
  });

  WeatherState copyWith({
    WeatherCondition? condition,
    String? location,
    String? stateName,
    String? country,
    String? date,
    double? temp,
    String? conditionText,
    double? feelsLike,
    double? tempMax,
    double? tempMin,
    String? airQuality,
    int? humidity,
    int? windSpeed,
    int? uvIndex,
    int? pressure,
    int? visibility,
    String? sunrise,
    String? sunset,
    bool? isLoading,
    List<HourlyWeatherModel>? hourly,
    List<DailyWeatherModel>? daily,
  }) {
    return WeatherState(
      condition: condition ?? this.condition,
      location: location ?? this.location,
      stateName: stateName ?? this.stateName,
      country: country ?? this.country,
      date: date ?? this.date,
      temp: temp ?? this.temp,
      conditionText: conditionText ?? this.conditionText,
      feelsLike: feelsLike ?? this.feelsLike,
      tempMax: tempMax ?? this.tempMax,
      tempMin: tempMin ?? this.tempMin,
      airQuality: airQuality ?? this.airQuality,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      uvIndex: uvIndex ?? this.uvIndex,
      pressure: pressure ?? this.pressure,
      visibility: visibility ?? this.visibility,
      sunrise: sunrise ?? this.sunrise,
      sunset: sunset ?? this.sunset,
      isLoading: isLoading ?? this.isLoading,
      hourly: hourly ?? this.hourly,
      daily: daily ?? this.daily,
    );
  }
}
