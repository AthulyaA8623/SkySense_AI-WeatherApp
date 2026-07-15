import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import '../services/insight_service.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'shared_glass_card.dart';
import 'shared_weather_icon.dart';

class DailyForecastList extends ConsumerStatefulWidget {
  const DailyForecastList({super.key});

  @override
  ConsumerState<DailyForecastList> createState() => _DailyForecastListState();
}

class _DailyForecastListState extends ConsumerState<DailyForecastList> {
  ForecastInsightsData? _insights;
  bool _insightsLoading = false;

  String _formatDay(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dt.weekday - 1];
  }

  String _formatDate(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }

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
    final daily = weatherState.daily;

    if (_insights == null && !_insightsLoading && weatherState.location.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadInsights(weatherState));
    }

    if (weatherState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (daily.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text('No forecast data available', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final isMobile  = width < 600;
    // final isTablet  = width >= 600 && width <= 1024;
    final isDesktop = width > 1024;
    // isCompact = mobile or tablet (no wide row layout)
    final isCompact = !isDesktop;

    // Get hourly data for today's rain mini-chart (next 5 hours)
    // final now = DateTime.now();
    // final todayHours = weatherState.hourly.where((h) {
    //   final ht = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
    //   if (ht == null) return false;
    //   return ht.isAfter(now.subtract(const Duration(minutes: 30))) && ht.isBefore(now.add(const Duration(hours: 6)));
    // }).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Day cards ────────────────────────────────────────────────────
          ...daily.asMap().entries.map((entry) {
            final i = entry.key;
            final f = entry.value;

            final minT = tempUnit == TempUnit.celsius ? f.minTempC : f.minTempF;
            final maxT = tempUnit == TempUnit.celsius ? f.maxTempC : f.maxTempF;
            // final unitSuffix = tempUnit == TempUnit.celsius ? 'C' : 'F';

            final today = DateTime.now();
            final dayDt = DateTime.tryParse(f.date);
            final isNight = dayDt != null && dayDt.day == today.day && (today.hour >= 18 || today.hour < 6);

            final cardContent = isCompact
                ? Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(i == 0 ? 'Today' : _formatDay(f.date).substring(0, 3),
                                style: TextStyle(fontSize: isMobile ? 14 : 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                            Text(_formatDate(f.date), style: TextStyle(fontSize: isMobile ? 11 : 12, color: AppColors.textSecondary)),
                          ]),
                          Row(children: [
                            WeatherIconWidget(conditionText: f.conditionText, isNight: isNight, size: isMobile ? 20 : 24, conditionCode: f.conditionCode),
                            const SizedBox(width: 8),
                            Text(f.conditionText, style: TextStyle(fontSize: isMobile ? 11 : 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          ]),
                        ],
                      ),
                      const Divider(color: Color(0x0F000000), height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [
                            Text('${maxT.round()}°', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                            const Text(' / ', style: TextStyle(color: AppColors.textMuted)),
                            Text('${minT.round()}°', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                          ]),
                          Row(children: [
                            const Icon(Icons.water_drop_outlined, color: AppColors.primaryBlue, size: 14),
                            const SizedBox(width: 2),
                            Text('${f.chanceOfRain}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          ]),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      // Day & Date
                      Expanded(
                        flex: 3,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(i == 0 ? 'Today' : _formatDay(f.date),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                          Text(_formatDate(f.date), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                        ]),
                      ),
                      // Icon & Condition
                      Expanded(
                        flex: 5,
                        child: Row(children: [
                          WeatherIconWidget(conditionText: f.conditionText, isNight: isNight, size: 28, conditionCode: f.conditionCode),
                          const SizedBox(width: 14),
                          Expanded(child: Text(f.conditionText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ]),
                      ),
                      // High/Low
                      Expanded(
                        flex: 3,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(children: [
                            const Icon(Icons.arrow_upward_rounded, size: 14, color: Colors.redAccent),
                            Text('${maxT.round()}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                            const Text('  /  ', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                            const Icon(Icons.arrow_downward_rounded, size: 14, color: Colors.blueAccent),
                            Text('${minT.round()}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                          ]),
                          const Text('High / Low', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                        ]),
                      ),
                      // Precipitation
                      Expanded(
                        flex: 3,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(children: [
                            const Icon(Icons.water_drop_outlined, color: AppColors.primaryBlue, size: 16),
                            const SizedBox(width: 4),
                            Text('${f.chanceOfRain}%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                          ]),
                          const Text('Precipitation', style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                        ]),
                      ),
                    ],
                  );

            return Padding(
              padding: EdgeInsets.only(bottom: isMobile ? 8 : 12.0),
              child: Column(
                children: [
                  isCompact
                      ? GlassCard(
                          blur: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          borderRadius: BorderRadius.circular(20),
                          child: cardContent,
                        )
                      : SizedBox(
                          height: 100,
                          child: GlassCard(
                            blur: 20,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            borderRadius: BorderRadius.circular(20),
                            child: cardContent,
                          ),
                        ),

                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildAdvancedInsights(BuildContext context, WeatherState w, List<dynamic> todayHours,
      String unitSuffix, bool isMobile, bool isTablet, bool isDesktop) {
    final insights = _insights;
    final isLoading = _insightsLoading || insights == null;
    final p = isMobile ? 12.0 : 16.0;

    return Container(
      padding: EdgeInsets.all(p),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Advanced Daily Insights',
              style: TextStyle(
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          SizedBox(height: isMobile ? 10 : 14),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _insightColumns(context, w, todayHours, unitSuffix, insights, isLoading),
            )
          else if (isTablet)
            // Tablet: 2-column grid
            Column(children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _miniInsightCard(icon: Icons.air, color: const Color(0xFF5C6BC0), label: 'Wind & Humidity', value: '${w.windSpeed} km/h, Gusts ${(w.windSpeed * 1.4).round()} km/h', sub: 'Humidity: ${w.humidity}%')),
                  const SizedBox(width: 10),
                  Expanded(child: _miniInsightCard(icon: Icons.wb_sunny_outlined, color: const Color(0xFFFF9800), label: 'UV Index', value: 'UV Index: ${w.uvIndex} (${_uvLabel(w.uvIndex.toDouble())})', sub: 'Peak ${w.sunrise} - ${w.sunset}')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _miniInsightCard(icon: Icons.auto_awesome, color: AppColors.primaryBlue, label: 'AI Insight', value: isLoading ? 'Loading...' : insights.comfortScore.subtitle, sub: isLoading ? '' : insights.comfortScore.detail, isLoading: isLoading)),
                  const SizedBox(width: 10),
                  Expanded(child: _miniInsightCard(icon: Icons.solar_power_rounded, color: const Color(0xFF4CAF50), label: 'Solar Potential', value: isLoading ? 'Loading...' : insights.solarPotential.subtitle, sub: isLoading ? '' : insights.solarPotential.detail, isLoading: isLoading)),
                ],
              ),
            ])
          else
            // Mobile: stacked column
            _insightRow(context, w, todayHours, unitSuffix, insights, isLoading, true),
        ],
      ),
    );
  }

  List<Widget> _insightColumns(BuildContext context, WeatherState w, List todayHours, String unitSuffix, ForecastInsightsData? insights, bool isLoading) {
    return [
      // Col 1: Wind & Humidity + UV Index
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _miniInsightCard(
              icon: Icons.air,
              color: const Color(0xFF5C6BC0),
              label: 'Wind & Humidity',
              value: '${w.windSpeed} km/h, Gusts ${(w.windSpeed * 1.4).round()} km/h',
              sub: 'Humidity: ${w.humidity}%',
            ),
            const SizedBox(height: 8),
            _miniInsightCard(
              icon: Icons.wb_sunny_outlined,
              color: const Color(0xFFFF9800),
              label: 'UV Index',
              value: 'UV Index: ${w.uvIndex} (${_uvLabel(w.uvIndex.toDouble())})',
              sub: 'Peak ${w.sunrise} - ${w.sunset}',
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      // Col 2: Rain mini chart + Solar Potential
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todayHours.isNotEmpty)
              _miniRainChart(todayHours),
            const SizedBox(height: 8),
            _miniInsightCard(
              icon: Icons.solar_power_rounded,
              color: const Color(0xFF4CAF50),
              label: 'Solar Potential',
              value: isLoading ? 'Loading...' : insights!.solarPotential.subtitle,
              sub: isLoading ? '' : insights!.solarPotential.detail,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      // Col 3: AI Insight
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _miniInsightCard(
              icon: Icons.auto_awesome,
              color: AppColors.primaryBlue,
              label: 'AI Insight',
              value: isLoading ? 'Loading...' : insights!.comfortScore.subtitle,
              sub: isLoading ? '' : insights!.comfortScore.detail,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    ];
  }

  Widget _insightRow(BuildContext context, WeatherState w, List todayHours, String unitSuffix, ForecastInsightsData? insights, bool isLoading, bool isCompact) {
    return Column(
      children: [
        _miniInsightCard(icon: Icons.air, color: const Color(0xFF5C6BC0), label: 'Wind & Humidity', value: '${w.windSpeed} km/h', sub: 'Humidity: ${w.humidity}%'),
        const SizedBox(height: 8),
        _miniInsightCard(icon: Icons.wb_sunny_outlined, color: const Color(0xFFFF9800), label: 'UV Index', value: 'UV Index: ${w.uvIndex} (${_uvLabel(w.uvIndex.toDouble())})', sub: ''),
        const SizedBox(height: 8),
        _miniInsightCard(
          icon: Icons.auto_awesome, color: AppColors.primaryBlue, label: 'AI Insight',
          value: isLoading ? 'Loading...' : insights!.comfortScore.subtitle,
          sub: isLoading ? '' : insights!.comfortScore.detail,
          isLoading: isLoading,
        ),
        const SizedBox(height: 8),
        _miniInsightCard(
          icon: Icons.solar_power_rounded, color: const Color(0xFF4CAF50), label: 'Solar Potential',
          value: isLoading ? 'Loading...' : insights!.solarPotential.subtitle,
          sub: isLoading ? '' : insights!.solarPotential.detail,
          isLoading: isLoading,
        ),
      ],
    );
  }

  Widget _miniInsightCard({required IconData icon, required Color color, required String label, required String value, required String sub, bool isLoading = false}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                if (isLoading)
                  const Padding(padding: EdgeInsets.only(top: 4), child: LinearProgressIndicator())
                else ...[
                  Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  if (sub.isNotEmpty)
                    Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniRainChart(List todayHours) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Detailed Rain Prediction', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: todayHours.map<Widget>((h) {
              final hourDt = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
              int hr = hourDt?.hour ?? 0;
              final ampm = hr >= 12 ? 'PM' : 'AM';
              hr = hr % 12; if (hr == 0) hr = 12;
              final barH = ((h.chanceOfRain as int) / 100.0 * 40).clamp(2.0, 40.0);
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${h.chanceOfRain}%', style: const TextStyle(fontSize: 8, color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Container(
                      height: barH,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('$hr$ampm', style: const TextStyle(fontSize: 7, color: AppColors.textSecondary)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _uvLabel(double uv) {
    if (uv <= 2) return 'Low';
    if (uv <= 5) return 'Moderate';
    if (uv <= 7) return 'High';
    if (uv <= 10) return 'Very High';
    return 'Extreme';
  }
}
