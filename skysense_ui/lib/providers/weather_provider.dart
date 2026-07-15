import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/location_model.dart';
import '../repositories/weather_repository.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';
import 'settings_provider.dart';
// We re-export WeatherState and WeatherCondition from app_state_providers for now
import 'app_state_providers.dart' show WeatherState, WeatherCondition;

// ── Dependency Providers ────────────────────────────────────────────────────

final weatherServiceProvider = Provider<WeatherService>((ref) {
  return WeatherService();
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepository(
    weatherService: ref.watch(weatherServiceProvider),
    locationService: ref.watch(locationServiceProvider),
    prefsService: ref.watch(preferencesServiceProvider),
  );
});

// ── Weather Notifier ────────────────────────────────────────────────────────

class WeatherNotifier extends Notifier<WeatherState> {
  @override
  WeatherState build() {
    // Return an initial empty/loading state.
    // The actual fetch is usually triggered on app startup or immediately after.
    return WeatherState(
      condition: WeatherCondition.sunny,
      location: '...',
      stateName: '',
      country: '',
      date: '...',
      temp: 0,
      conditionText: 'Loading...',
      feelsLike: 0,
      tempMax: 0,
      tempMin: 0,
      airQuality: '...',
      humidity: 0,
      windSpeed: 0,
      uvIndex: 0,
      pressure: 0,
      visibility: 0,
      sunrise: '--',
      sunset: '--',
      isLoading: true,
    );
  }

  /// Fetches weather for a specific query (city or coordinates)
  Future<void> fetchWeatherData(String query) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final repository = ref.read(weatherRepositoryProvider);
      final newState = await repository.getWeather(query);
      state = newState;
    } catch (e) {
      // In a real app we might set an error state here.
      // For now, just stop loading.
      state = state.copyWith(isLoading: false);
      // Optionally handle the error visually via a separate provider or UI callback.
    }
  }

  /// Fetches weather for the current GPS location
  Future<void> fetchWeatherForCurrentLocation() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final repository = ref.read(weatherRepositoryProvider);
      final newState = await repository.getWeatherForCurrentLocation();
      state = newState;
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final weatherProvider = NotifierProvider<WeatherNotifier, WeatherState>(() {
  return WeatherNotifier();
});

// ── Search/Autocomplete Provider ────────────────────────────────────────────

final searchResultsProvider = FutureProvider.family<List<LocationModel>, String>((ref, query) async {
  if (query.length < 3) return [];
  
  final repository = ref.read(weatherRepositoryProvider);
  return repository.searchLocations(query);
});
