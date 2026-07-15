import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/preferences_service.dart';

// ── Base Providers ──────────────────────────────────────────────────────────

/// SharedPreferences Provider (must be overridden in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// PreferencesService Provider
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return PreferencesService(prefs);
});

// ── Settings Enums ──────────────────────────────────────────────────────────

enum TempUnit {
  celsius,
  fahrenheit,
}

enum ForecastInterval {
  every1Hour,
  every2Hours,
}

// ── State Notifiers ─────────────────────────────────────────────────────────

/// Temperature Unit Notifier (persisted)
class TempUnitNotifier extends Notifier<TempUnit> {
  @override
  TempUnit build() {
    final prefsService = ref.read(preferencesServiceProvider);
    final saved = prefsService.getTempUnit();
    if (saved == TempUnit.fahrenheit.name) {
      return TempUnit.fahrenheit;
    }
    return TempUnit.celsius;
  }

  void setUnit(TempUnit unit) {
    state = unit;
    ref.read(preferencesServiceProvider).setTempUnit(unit.name);
  }
}

final tempUnitProvider = NotifierProvider<TempUnitNotifier, TempUnit>(() {
  return TempUnitNotifier();
});

/// Forecast Interval Notifier (persisted)
class ForecastIntervalNotifier extends Notifier<ForecastInterval> {
  @override
  ForecastInterval build() {
    final prefsService = ref.read(preferencesServiceProvider);
    final saved = prefsService.getForecastInterval();
    if (saved == ForecastInterval.every2Hours.name) {
      return ForecastInterval.every2Hours;
    }
    return ForecastInterval.every1Hour;
  }

  void setInterval(ForecastInterval interval) {
    state = interval;
    ref.read(preferencesServiceProvider).setForecastInterval(interval.name);
  }
}

final forecastIntervalProvider = NotifierProvider<ForecastIntervalNotifier, ForecastInterval>(() {
  return ForecastIntervalNotifier();
});

// ── Helper Functions ────────────────────────────────────────────────────────

double celsiusToFahrenheit(double celsius) {
  return (celsius * 9 / 5) + 32;
}

String formatTemp(double celsius, TempUnit unit) {
  if (unit == TempUnit.fahrenheit) {
    return '${celsiusToFahrenheit(celsius).round()}°F';
  }
  return '${celsius.round()}°C';
}

String formatTempRaw(double celsius, TempUnit unit) {
  if (unit == TempUnit.fahrenheit) {
    return '${celsiusToFahrenheit(celsius).round()}';
  }
  return '${celsius.round()}';
}
