import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import '../services/insight_service.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PRECIPITATION CHART TAB
// ─────────────────────────────────────────────────────────────────────────────

class PrecipitationChart extends ConsumerStatefulWidget {
  const PrecipitationChart({super.key});

  @override
  ConsumerState<PrecipitationChart> createState() => _PrecipitationChartState();
}

class _PrecipitationChartState extends ConsumerState<PrecipitationChart> {
  ForecastInsightsData? _insights;
  bool _insightsLoading = false;

  Future<void> _loadInsights(WeatherState w) async {
    if (_insightsLoading) return;
    setState(() => _insightsLoading = true);
    final data = await InsightService().fetchInsights(
      location: w.location,
      tempC: w.temp,
      humidity: w.humidity,
      uvIndex: w.uvIndex.toDouble(),
      windKph: w.windSpeed.toDouble(),
      conditionText: w.conditionText,
      chanceOfRain: w.daily.isNotEmpty ? w.daily.first.chanceOfRain : 0,
      sunrise: w.sunrise,
      sunset: w.sunset,
      feelsLikeC: w.feelsLike,
    );
    if (mounted) setState(() { _insights = data; _insightsLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherProvider);
    final tempUnit = ref.watch(tempUnitProvider);

    if (_insights == null && !_insightsLoading && weatherState.location.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadInsights(weatherState));
    }

    final now = DateTime.now();
    final twentyFourHoursLater = now.add(const Duration(hours: 24));
    final upcomingHours = weatherState.hourly.where((h) {
      final hourTime = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
      if (hourTime == null) return false;
      return hourTime.isAfter(now.subtract(const Duration(minutes: 59))) &&
             hourTime.isBefore(twentyFourHoursLater);
    }).toList();

    final width = MediaQuery.sizeOf(context).width;
    final isMobile  = width < 600;
    final isTablet  = width >= 600 && width <= 1024;
    final sidebarWidth = isTablet ? 180.0 : 230.0;

    if (upcomingHours.isEmpty) {
      return const SizedBox(height: 250, child: Center(child: Text('No data')));
    }

    final mainContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Chance of Rain bars ──────────────────────────────────────────
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Chance of Rain', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 16),
              SizedBox(
                height: 140 ,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: upcomingHours.map((h) {
                      final hourDt = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
                      int hour = hourDt?.hour ?? 0;
                      final ampm = hour >= 12 ? 'PM' : 'AM';
                      hour = hour % 12;
                      if (hour == 0) hour = 12;
                      final barHeight = (h.chanceOfRain / 100) * 60;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${h.chanceOfRain}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                            const SizedBox(height: 4),
                            Container(
                              width: 24,
                              height: barHeight < 4 ? 4 : barHeight,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF82B1FF), AppColors.primaryBlue],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('$hour $ampm', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Hourly Wind Forecast ─────────────────────────────────────────
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hourly Wind Forecast', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: upcomingHours.map((h) {
                    final hourDt = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
                    int hr = hourDt?.hour ?? 0;
                    final ampm = hr >= 12 ? 'PM' : 'AM';
                    hr = hr % 12; if (hr == 0) hr = 12;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          Icon(Icons.air, size: 18, color: AppColors.primaryBlue.withValues(alpha: 0.8)),
                          const SizedBox(height: 4),
                          Text('${h.windKph.round()} km/h', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text('$hr $ampm', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Hourly Feels Like ─────────────────────────────────────────────
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hourly Feels Like Temperature', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 13),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: upcomingHours.map((h) {
                    final hourDt = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
                    int hr = hourDt?.hour ?? 0;
                    final ampm = hr >= 12 ? 'PM' : 'AM';
                    hr = hr % 12; if (hr == 0) hr = 12;
                    final feelsLike = tempUnit == TempUnit.celsius ? h.feelsLikeC : (h.feelsLikeC * 9 / 5 + 32);
                    final unit = tempUnit == TempUnit.celsius ? 'C' : 'F';
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('${feelsLike.round()}°$unit', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                          ),
                          const SizedBox(height: 6),
                          Text('$hr $ampm', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    // ── Right sidebar ──────────────────────────────────────────────────────
    final sidebar = _buildSidebar(weatherState);

    if (isMobile) {
      // Mobile: all stacked
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [mainContent, const SizedBox(height: 12), sidebar],
      );
    } else if (isTablet) {
      // Tablet: sidebar below main content but in a 2/3 + 1/3 wrap
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mainContent,
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: sidebar),
          ]),
        ],
      );
    } else {
      // Desktop: side by side
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: mainContent),
          const SizedBox(width: 16),
          SizedBox(width: sidebarWidth, child: sidebar),
        ],
      );
    }
  }

  Widget _buildSidebar(WeatherState w) {
    final insights = _insights;
    return Column(
      children: [
        // Current Conditions
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Current Conditions', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _condBadge(Icons.thermostat, '${w.temp.round()}°C'),
                  _condBadge(Icons.water_drop_outlined, '${w.humidity}%'),
                  _condBadge(Icons.speed, '${w.pressure} hPa'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Solar Potential
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.solar_power_rounded, color: Color(0xFF4CAF50), size: 16),
                const SizedBox(width: 6),
                const Text('Solar Potential', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 6),
              insights == null
                  ? const LinearProgressIndicator()
                  : Text(insights.solarPotential.subtitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF4CAF50))),
              if (insights != null)
                Text(insights.solarPotential.detail, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // AI Insight
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.auto_awesome, color: AppColors.primaryBlue, size: 15),
                const SizedBox(width: 6),
                const Text('AI Insight', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 6),
              insights == null
                  ? const LinearProgressIndicator()
                  : Text(insights.comfortScore.subtitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
              if (insights != null)
                Text(insights.comfortScore.detail, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // AQI
        _glassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Air Quality Index (AQI)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _aqiColor(w.airQuality).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _aqiColor(w.airQuality).withValues(alpha: 0.4)),
                ),
                child: Text('AQI: ${w.airQuality}', style: TextStyle(fontWeight: FontWeight.w800, color: _aqiColor(w.airQuality))),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _aqiColor(String aqi) {
    final lower = aqi.toLowerCase();
    if (lower.contains('good') || lower.contains('excellent')) return const Color(0xFF4CAF50);
    if (lower.contains('moderate') || lower.contains('fair')) return const Color(0xFFFFEB3B);
    if (lower.contains('unhealthy') || lower.contains('poor')) return const Color(0xFFFF9800);
    if (lower.contains('hazard') || lower.contains('very')) return const Color(0xFFEF5350);
    // Fallback: try parsing as number
    final v = int.tryParse(aqi) ?? 0;
    if (v <= 50) return const Color(0xFF4CAF50);
    if (v <= 100) return const Color(0xFFFFEB3B);
    if (v <= 150) return const Color(0xFFFF9800);
    return const Color(0xFFEF5350);
  }

  Widget _condBadge(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryBlue),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: AppRadius.cardLarge,
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UV CHART TAB
// ─────────────────────────────────────────────────────────────────────────────

class UvChart extends ConsumerStatefulWidget {
  const UvChart({super.key});

  @override
  ConsumerState<UvChart> createState() => _UvChartState();
}

class _UvChartState extends ConsumerState<UvChart> {
  ForecastInsightsData? _insights;
  bool _insightsLoading = false;

  Future<void> _loadInsights(WeatherState w) async {
    if (_insightsLoading) return;
    setState(() => _insightsLoading = true);
    final data = await InsightService().fetchInsights(
      location: w.location,
      tempC: w.temp,
      humidity: w.humidity,
      uvIndex: w.uvIndex.toDouble(),
      windKph: w.windSpeed.toDouble(),
      conditionText: w.conditionText,
      chanceOfRain: w.daily.isNotEmpty ? w.daily.first.chanceOfRain : 0,
      sunrise: w.sunrise,
      sunset: w.sunset,
      feelsLikeC: w.feelsLike,
    );
    if (mounted) setState(() { _insights = data; _insightsLoading = false; });
  }

  Color _uvColor(double uv) {
    if (uv <= 2) return const Color(0xFF43A047);
    if (uv <= 5) return const Color(0xFFFDD835);
    if (uv <= 7) return const Color(0xFFFB8C00);
    if (uv <= 10) return const Color(0xFFE53935);
    return const Color(0xFF8E24AA);
  }

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherProvider);

    if (_insights == null && !_insightsLoading && weatherState.location.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadInsights(weatherState));
    }

    final now = DateTime.now();
    final twentyFourHoursLater = now.add(const Duration(hours: 24));
    final upcomingHours = weatherState.hourly.where((h) {
      final hourTime = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
      if (hourTime == null) return false;
      return hourTime.isAfter(now.subtract(const Duration(minutes: 59))) &&
             hourTime.isBefore(twentyFourHoursLater);
    }).toList();

    if (upcomingHours.isEmpty) {
      return const SizedBox(height: 250, child: Center(child: Text('No data')));
    }

    const double maxUv = 12.0;
    final width = MediaQuery.sizeOf(context).width;
    final isMobile  = width < 600;
    final isTablet  = width >= 600 && width <= 1024;
    final sidebarWidth = isTablet ? 180.0 : 230.0;

    final chartCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: AppRadius.cardLarge,
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daily UV Index', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legend('Low (0-2)', const Color(0xFF43A047)),
              _legend('Moderate (3-5)', const Color(0xFFFDD835)),
              _legend('High (6-7)', const Color(0xFFFB8C00)),
              _legend('Very High (8-10)', const Color(0xFFE53935)),
              _legend('Extreme (11+)', const Color(0xFF8E24AA)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 240,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: upcomingHours.map((h) {
                  final hourDt = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
                  int hour = hourDt?.hour ?? 0;
                  final ampm = hour >= 12 ? 'PM' : 'AM';
                  hour = hour % 12;
                  if (hour == 0) hour = 12;
                  final displayUv = h.uvIndex > maxUv ? maxUv : h.uvIndex;
                  final barHeight = (displayUv / maxUv) * 170;
                  final color = _uvColor(h.uvIndex);

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(h.uvIndex.toStringAsFixed(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
                        const SizedBox(height: 6),
                        Container(
                          width: 28,
                          height: barHeight < 4 ? 4 : barHeight,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('$hour $ampm', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Bottom legend repeat
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legend('Low (0-2)', const Color(0xFF43A047)),
              _legend('Moderate (3-5)', const Color(0xFFFDD835)),
              _legend('High (6-7)', const Color(0xFFFB8C00)),
              _legend('Very High (8-10)', const Color(0xFFE53935)),
              _legend('Extreme (11+)', const Color(0xFF8E24AA)),
            ],
          ),
        ],
      ),
    );

    // Right sidebar
    final insights = _insights;
    final sidebarCards = [
      _SidebarInsight(
        icon: Icons.wb_sunny_rounded,
        color: const Color(0xFFFF9800),
        insight: insights?.comfortScore ?? ForecastInsight.loading('AI Insight: Optimal Solar Hours'),
      ),
      _SidebarInsight(
        icon: Icons.cloud_rounded,
        color: const Color(0xFF5C6BC0),
        insight: insights?.weatherEvent ?? ForecastInsight.loading('Weather Event Tracker'),
      ),
      _SidebarInsight(
        icon: Icons.terrain_rounded,
        color: const Color(0xFF78909C),
        insight: insights?.uvAlert ?? ForecastInsight.loading('Local Environment Data: UV Albedo'),
      ),
    ];

    final sidebar = Column(
      children: sidebarCards.map((s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x0F000000)),
          ),
          child: insights == null
              ? Row(children: [
                  Icon(s.icon, color: s.color, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(child: LinearProgressIndicator()),
                ])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(s.icon, color: s.color, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(s.insight.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 6),
                    Text(s.insight.subtitle, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: s.color)),
                    const SizedBox(height: 4),
                    Text(s.insight.detail, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.35), maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                ),
        ),
      )).toList(),
    );

    if (isMobile) {
      return Column(children: [chartCard, const SizedBox(height: 12), sidebar]);
    } else if (isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          chartCard,
          const SizedBox(height: 12),
          Row(children: [Expanded(child: sidebar)]),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: chartCard),
        const SizedBox(width: 16),
        SizedBox(width: sidebarWidth, child: sidebar),
      ],
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _SidebarInsight {
  final IconData icon;
  final Color color;
  final ForecastInsight insight;
  const _SidebarInsight({required this.icon, required this.color, required this.insight});
}
