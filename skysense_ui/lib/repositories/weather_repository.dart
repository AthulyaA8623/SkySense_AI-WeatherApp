import '../models/location_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import '../services/preferences_service.dart';
import '../providers/app_state_providers.dart' show WeatherState;
import '../core/utils/weather_utils.dart';
import '../core/utils/date_formatter.dart';

/// Repository that orchestrates data fetching and maps API models to the app's WeatherState entity
class WeatherRepository {
  final WeatherService weatherService;
  final LocationService locationService;
  final PreferencesService prefsService;

  WeatherRepository({
    required this.weatherService,
    required this.locationService,
    required this.prefsService,
  });

  /// Fetches weather for a given query (city name or lat,lon)
  Future<WeatherState> getWeather(String query) async {
    final response = await weatherService.fetchForecast(query);
    
    // Save last successful search
    if (!query.contains(',')) {
      await prefsService.setLastCity(response.current.locationName);
    }
    
    return _mapResponseToState(response);
  }

  /// Tries to get weather for current GPS location.
  /// Falls back to last known location or default city if GPS fails.
  Future<WeatherState> getWeatherForCurrentLocation() async {
    try {
      final position = await locationService.getCurrentPosition();
      if (position != null) {
        await prefsService.setLastCoords(position.latitude, position.longitude);
        final query = locationService.positionToQuery(position);
        return await getWeather(query);
      }
    } catch (_) {
      // Ignore location errors and fall through to fallbacks
    }

    // Fallback 1: Last known coords
    final lastLat = prefsService.getLastLat();
    final lastLon = prefsService.getLastLon();
    if (lastLat != null && lastLon != null) {
      return await getWeather('$lastLat,$lastLon');
    }

    // Fallback 2: Last searched city
    final lastCity = prefsService.getLastCity();
    if (lastCity != null) {
      return await getWeather(lastCity);
    }

    // Fallback 3: Default
    return await getWeather('Chennai');
  }

  /// Searches for autocomplete suggestions
  Future<List<LocationModel>> searchLocations(String query) async {
    if (query.length < 3) return [];
    
    // Fetch normal results
    var results = await weatherService.searchLocations(query);
    
    // If user didn't specify a country/region with a comma, try explicitly searching in India
    // to fulfill the "Prioritize Indian locations" requirement, as WeatherAPI often returns
    // obscure foreign locations for common Indian names (e.g. Kerala -> Finland)
    if (!query.contains(',')) {
      try {
        final indiaResults = await weatherService.searchLocations('$query, India');
        // Combine results, avoiding duplicates by ID
        final existingIds = results.map((e) => e.id).toSet();
        for (final loc in indiaResults) {
          if (!existingIds.contains(loc.id)) {
            results.add(loc);
          }
        }
      } catch (_) {
        // Ignore errors from the secondary search
      }
    }
    
    return results;
  }

  /// Maps the raw API response to the app's unified WeatherState
  WeatherState _mapResponseToState(WeatherApiResponse response) {
    final current = response.current;
    final daily = response.daily.isNotEmpty ? response.daily.first : null;
    
    // Map condition
    final condition = WeatherUtils.mapCondition(current.conditionText);
    
    // Compute AQI from US EPA index if available, else default to Good (50)
    final aqiVal = current.usEpaIndex != null 
        ? WeatherUtils.epaIndexToAqi(current.usEpaIndex!) 
        : 50;
    final airQualityStatus = WeatherUtils.aqiToStatus(aqiVal);

    return WeatherState(
      condition: condition,
      location: current.locationName,
      stateName: current.region,
      country: current.country,
      date: DateFormatter.formatDate(current.localtime.split(' ').first),
      temp: current.tempC,
      conditionText: current.conditionText,
      feelsLike: current.feelsLikeC,
      tempMax: daily?.maxTempC ?? current.tempC,
      tempMin: daily?.minTempC ?? current.tempC,
      airQuality: airQualityStatus,
      humidity: current.humidity,
      windSpeed: current.windKph.toInt(),
      uvIndex: current.uvIndex.toInt(),
      pressure: current.pressureMb,
      visibility: current.visibilityKm.toInt(),
      sunrise: daily?.sunrise ?? '--',
      sunset: daily?.sunset ?? '--',
      isLoading: false,
      hourly: response.hourly,
      daily: response.daily,
    );
  }
}
