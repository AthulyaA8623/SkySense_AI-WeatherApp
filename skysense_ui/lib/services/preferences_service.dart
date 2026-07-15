import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

/// Thin wrapper around SharedPreferences for weather-related keys
class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  // ── Temperature Unit ─────────────────────────────────────
  String? getTempUnit() => _prefs.getString(AppConstants.prefKeyTempUnit);
  Future<void> setTempUnit(String unit) =>
      _prefs.setString(AppConstants.prefKeyTempUnit, unit);

  // ── Forecast Interval ────────────────────────────────────
  String? getForecastInterval() =>
      _prefs.getString(AppConstants.prefKeyForecastInterval);
  Future<void> setForecastInterval(String interval) =>
      _prefs.setString(AppConstants.prefKeyForecastInterval, interval);

  // ── Last searched city ───────────────────────────────────
  String? getLastCity() => _prefs.getString(AppConstants.prefKeyLastCity);
  Future<void> setLastCity(String city) =>
      _prefs.setString(AppConstants.prefKeyLastCity, city);

  // ── Last known coordinates ───────────────────────────────
  double? getLastLat() => _prefs.getDouble(AppConstants.prefKeyLastLat);
  double? getLastLon() => _prefs.getDouble(AppConstants.prefKeyLastLon);
  Future<void> setLastCoords(double lat, double lon) async {
    await _prefs.setDouble(AppConstants.prefKeyLastLat, lat);
    await _prefs.setDouble(AppConstants.prefKeyLastLon, lon);
  }
}
