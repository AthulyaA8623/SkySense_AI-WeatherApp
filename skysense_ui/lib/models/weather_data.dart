class CurrentWeather {
  final String location;
  final String date;
  final int temp;
  final String condition;
  final int feelsLike;
  final int tempMax;
  final int tempMin;
  final String airQuality;
  final int humidity;
  final int windSpeed;
  final int uvIndex;
  final int pressure;
  final int visibility;
  final String sunrise;
  final String sunset;

  CurrentWeather({
    required this.location,
    required this.date,
    required this.temp,
    required this.condition,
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
  });
}

class HourlyForecast {
  final String time;
  final String condition;
  final int temp;
  final int rainChance;

  HourlyForecast({
    required this.time,
    required this.condition,
    required this.temp,
    required this.rainChance,
  });
}

class DailyForecast {
  final String day;
  final String condition;
  final int tempMax;
  final int tempMin;
  final int rainChance;

  DailyForecast({
    required this.day,
    required this.condition,
    required this.tempMax,
    required this.tempMin,
    required this.rainChance,
  });
}

class AirQualityData {
  final int aqi;
  final String status;
  final double pm25;
  final double pm10;
  final double co;
  final double no2;
  final double o3;
  final String recommendation;

  AirQualityData({
    required this.aqi,
    required this.status,
    required this.pm25,
    required this.pm10,
    required this.co,
    required this.no2,
    required this.o3,
    required this.recommendation,
  });
}

class DummyData {
  static final CurrentWeather current = CurrentWeather(
    location: 'Chennai, India',
    date: 'Fri, 17 May 2024',
    temp: 31,
    condition: 'Mostly Sunny',
    feelsLike: 34,
    tempMax: 33,
    tempMin: 25,
    airQuality: 'Good',
    humidity: 68,
    windSpeed: 18,
    uvIndex: 5,
    pressure: 1012,
    visibility: 10,
    sunrise: '6:02 AM',
    sunset: '6:34 PM',
  );

  static final String aiSummary =
      'Good morning! Today will remain sunny with moderate UV levels. A light outfit and sunglasses are recommended. Stay hydrated!';

  static final List<HourlyForecast> hourly = [
    HourlyForecast(time: 'Now',   condition: 'Sunny',         temp: 31, rainChance: 0),
    HourlyForecast(time: '11 AM', condition: 'Sunny',         temp: 32, rainChance: 0),
    HourlyForecast(time: '12 PM', condition: 'Sunny',         temp: 33, rainChance: 5),
    HourlyForecast(time: '1 PM',  condition: 'Partly Cloudy', temp: 33, rainChance: 10),
    HourlyForecast(time: '2 PM',  condition: 'Partly Cloudy', temp: 32, rainChance: 15),
    HourlyForecast(time: '3 PM',  condition: 'Cloudy',        temp: 31, rainChance: 25),
    HourlyForecast(time: '4 PM',  condition: 'Partly Cloudy', temp: 30, rainChance: 10),
  ];

  static final List<DailyForecast> daily = [
    DailyForecast(day: 'Sat, 18 May', condition: 'Sunny',         tempMax: 34, tempMin: 26, rainChance: 10),
    DailyForecast(day: 'Sun, 19 May', condition: 'Partly Cloudy', tempMax: 33, tempMin: 26, rainChance: 20),
    DailyForecast(day: 'Mon, 20 May', condition: 'Light Rain',    tempMax: 31, tempMin: 25, rainChance: 60),
    DailyForecast(day: 'Tue, 21 May', condition: 'Thunderstorm',  tempMax: 30, tempMin: 24, rainChance: 80),
    DailyForecast(day: 'Wed, 22 May', condition: 'Cloudy',        tempMax: 32, tempMin: 25, rainChance: 30),
    DailyForecast(day: 'Thu, 23 May', condition: 'Sunny',         tempMax: 33, tempMin: 26, rainChance: 10),
    DailyForecast(day: 'Fri, 24 May', condition: 'Partly Cloudy', tempMax: 33, tempMin: 25, rainChance: 20),
  ];

  static final AirQualityData aqi = AirQualityData(
    aqi: 42,
    status: 'Good',
    pm25: 12.5,
    pm10: 24.0,
    co: 0.3,
    no2: 15.2,
    o3: 45.1,
    recommendation:
        'Air quality is ideal for most individuals; enjoy your normal outdoor activities.',
  );
}
