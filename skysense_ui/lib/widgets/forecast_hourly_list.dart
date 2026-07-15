import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hourly_weather.dart';
import '../providers/app_state_providers.dart';
import '../services/insight_service.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'shared_weather_icon.dart';

// ── Shared responsive breakpoints ──────────────────────────────────────────
// mobile  < 600
// tablet  600 – 1024
// desktop > 1024

class HourlyForecastList extends ConsumerStatefulWidget {
  final double? customHeight;
  const HourlyForecastList({super.key, this.customHeight});

  @override
  ConsumerState<HourlyForecastList> createState() => _HourlyForecastListState();
}

class _HourlyForecastListState extends ConsumerState<HourlyForecastList> {
  final ScrollController _scrollController = ScrollController();
  ForecastInsightsData? _insights;
  bool _insightsLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

  String _formatTime(String timeStr, bool isNow) {
    if (isNow) return 'Now';
    final dt = DateTime.tryParse(timeStr.replaceAll(' ', 'T'));
    if (dt == null) return timeStr;
    int hour = dt.hour;
    final ampm = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour $ampm';
  }

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherProvider);
    final tempUnit = ref.watch(tempUnitProvider);
    final interval = ref.watch(forecastIntervalProvider);
    final width = MediaQuery.sizeOf(context).width;

    // Consistent breakpoints
    final isMobile  = width < 600;
    final isTablet  = width >= 600 && width <= 1024;
    final isDesktop = width > 1024;

    // Card sizing per device
    final cardWidth        = isMobile ? 76.0 : isTablet ? 86.0 : 96.0;
    final cardHeight       = isMobile ? 200.0 : isTablet ? 210.0 : 220.0;
    final iconSize         = isMobile ? 22.0 : isTablet ? 26.0 : 30.0;
    final tempFontSize     = isMobile ? 13.0 : isTablet ? 15.0 : 17.0;
    final labelFontSize    = isMobile ? 9.0  : isTablet ? 10.0 : 11.0;
    final timeFontSize     = isMobile ? 10.0 : isTablet ? 11.0 : 12.0;

    // Insight grid
    final insightCols      = isMobile ? 2 : isTablet ? 2 : 4;
    final insightAspect    = isMobile ? 1.05 : isTablet ? 1.15 : 1.4;

    // Load insights once
    if (_insights == null && !_insightsLoading && weatherState.location.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadInsights(weatherState));
    }

    final now = DateTime.now();
    final cutoff = now.add(const Duration(hours: 24));
    final upcomingHours = weatherState.hourly.where((h) {
      final ht = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
      if (ht == null) return false;
      return ht.isAfter(now.subtract(const Duration(minutes: 59))) && ht.isBefore(cutoff);
    }).toList();

    final List<HourlyWeatherModel> filteredHours = [];
    for (int i = 0; i < upcomingHours.length; i++) {
      if (interval == ForecastInterval.every2Hours) {
        if (i % 2 == 0) filteredHours.add(upcomingHours[i]);
      } else {
        filteredHours.add(upcomingHours[i]);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hourly scroll strip ──────────────────────────────────────────
          Container(
            padding: EdgeInsets.symmetric(
              vertical: isMobile ? 12 : 16,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: AppRadius.cardLarge,
              border: Border.all(color: const Color(0x0F000000)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
                  child: Text(
                    'Hourly Forecast',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : isTablet ? 15 : 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: isMobile ? 10 : 14),
                Row(
                  children: [
                    // Left arrow — tablet & desktop only
                    if (!isMobile)
                      IconButton(
                        icon: Icon(Icons.chevron_left_rounded,
                            size: isTablet ? 28 : 32,
                            color: AppColors.textSecondary),
                        onPressed: () {
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              (_scrollController.offset - 300).clamp(
                                  0.0, _scrollController.position.maxScrollExtent),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                      ),
                    Expanded(
                      child: SizedBox(
                        height: cardHeight,
                        child: Scrollbar(
                          controller: _scrollController,
                          thumbVisibility: !isMobile,
                          thickness: isMobile ? 0 : 5,
                          radius: const Radius.circular(8),
                          child: ListView.builder(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.only(
                              left: isMobile ? 8 : 12,
                              right: isMobile ? 8 : 12,
                              bottom: isMobile ? 4 : 10,
                            ),
                            itemCount: filteredHours.length,
                            itemBuilder: (context, index) {
                              final f = filteredHours[index];
                              final isNow = index == 0;
                              final temp = tempUnit == TempUnit.celsius
                                  ? f.tempC
                                  : f.tempF;
                              final feelsLike = tempUnit == TempUnit.celsius
                                  ? f.feelsLikeC
                                  : (f.feelsLikeC * 9 / 5 + 32);
                              final hourDt = DateTime.tryParse(
                                  f.time.replaceAll(' ', 'T'));
                              final isNight = hourDt != null &&
                                  (hourDt.hour >= 18 || hourDt.hour < 6);

                              return Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: isMobile ? 4 : 6),
                                child: AnimatedContainer(
                                  width: cardWidth,
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color: isNow
                                        ? const Color(0xFFD2E8FF)
                                        : Colors.white,
                                    borderRadius: AppRadius.cardLarge,
                                    border: Border.all(
                                      color: isNow
                                          ? AppColors.primaryBlue
                                              .withValues(alpha: 0.35)
                                          : const Color(0x0F000000),
                                      width: isNow ? 1.5 : 1.0,
                                    ),
                                    boxShadow: isNow
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primaryBlue
                                                  .withValues(alpha: 0.08),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            )
                                          ]
                                        : [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.02),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            )
                                          ],
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: isMobile ? 8 : 10,
                                      horizontal: isMobile ? 4 : 6,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // Time
                                        Text(
                                          _formatTime(f.time, isNow),
                                          style: TextStyle(
                                            fontSize: timeFontSize,
                                            fontWeight: isNow
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: isNow
                                                ? AppColors.primaryBlue
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: isMobile ? 5 : 7),
                                        WeatherIconWidget(
                                          conditionText: f.conditionText,
                                          isNight: isNight,
                                          size: iconSize,
                                        ),
                                        SizedBox(height: isMobile ? 5 : 7),
                                        // Temp
                                        Text(
                                          '${temp.round()}°',
                                          style: TextStyle(
                                            fontSize: tempFontSize,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: isMobile ? 3 : 4),
                                        // Rain %
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.water_drop_outlined,
                                                size: labelFontSize + 1,
                                                color: AppColors.primaryBlue),
                                            const SizedBox(width: 1),
                                            Text(
                                              '${f.chanceOfRain}%',
                                              style: TextStyle(
                                                fontSize: labelFontSize,
                                                color: AppColors.primaryBlue,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: isMobile ? 2 : 3),
                                        // Humidity
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.opacity,
                                                size: labelFontSize + 1,
                                                color: const Color(0xFF6B9FD4)),
                                            const SizedBox(width: 1),
                                            Text(
                                              '${f.humidity}%',
                                              style: TextStyle(
                                                fontSize: labelFontSize,
                                                color: AppColors.textSecondary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: isMobile ? 2 : 3),
                                        // Wind
                                        Text(
                                          '${f.windKph.round()} km/h',
                                          style: TextStyle(
                                            fontSize: labelFontSize,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        SizedBox(height: isMobile ? 2 : 3),
                                        // Feels like
                                        Text(
                                          'Feels ${feelsLike.round()}°',
                                          style: TextStyle(
                                            fontSize: labelFontSize,
                                            color: AppColors.textMuted,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    // Right arrow — tablet & desktop only
                    if (!isMobile)
                      IconButton(
                        icon: Icon(Icons.chevron_right_rounded,
                            size: isTablet ? 28 : 32,
                            color: AppColors.textSecondary),
                        onPressed: () {
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              (_scrollController.offset + 300).clamp(
                                  0.0, _scrollController.position.maxScrollExtent),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: isMobile ? 12 : 16),

          // ── AI Insight Cards Grid ────────────────────────────────────────
          _buildInsightGrid(context, isMobile, isTablet, isDesktop,
              insightCols, insightAspect),
        ],
      ),
    );
  }

  Widget _buildInsightGrid(BuildContext context, bool isMobile, bool isTablet,
      bool isDesktop, int cols, double aspect) {
    final insights = _insights;
    final isLoading = _insightsLoading || insights == null;

    final cards = [
      _InsightCardData(
        icon: Icons.wb_sunny_rounded,
        color: const Color(0xFFFF9800),
        insight: isLoading
            ? ForecastInsight.loading('Comfort Score')
            : insights.comfortScore,
      ),
      _InsightCardData(
        icon: Icons.solar_power_rounded,
        color: const Color(0xFF4CAF50),
        insight: isLoading
            ? ForecastInsight.loading('Solar Potential')
            : insights.solarPotential,
      ),
      _InsightCardData(
        icon: Icons.cloud_rounded,
        color: const Color(0xFF5C6BC0),
        insight: isLoading
            ? ForecastInsight.loading('Weather Event Tracker')
            : insights.weatherEvent,
      ),
      _InsightCardData(
        icon: Icons.warning_amber_rounded,
        color: const Color(0xFFEF5350),
        insight: isLoading
            ? ForecastInsight.loading('UV Alert')
            : insights.uvAlert,
      ),
    ];

    return GridView.count(
      crossAxisCount: cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: isMobile ? 10 : 14,
      mainAxisSpacing: isMobile ? 10 : 14,
      childAspectRatio: aspect,
      children:
          cards.map((c) => _buildInsightCard(c, isLoading, isMobile, isTablet)).toList(),
    );
  }

  Widget _buildInsightCard(_InsightCardData card, bool isLoading,
      bool isMobile, bool isTablet) {
    final titleSize  = isMobile ? 10.0 : isTablet ? 11.0 : 11.0;
    final subSize    = isMobile ? 12.0 : isTablet ? 13.0 : 14.0;
    final detailSize = isMobile ? 10.0 : isTablet ? 11.0 : 11.0;
    final padding    = isMobile ? 12.0 : isTablet ? 14.0 : 16.0;
    final iconSize   = isMobile ? 16.0 : isTablet ? 18.0 : 20.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x0F000000)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: isLoading
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(card.icon, color: card.color, size: iconSize + 6),
                const SizedBox(height: 10),
                const SizedBox(
                    width: 60,
                    height: 6,
                    child: LinearProgressIndicator()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(card.icon, color: card.color, size: iconSize),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        card.insight.title,
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  card.insight.subtitle,
                  style: TextStyle(
                    fontSize: subSize,
                    fontWeight: FontWeight.w800,
                    color: card.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    card.insight.detail,
                    style: TextStyle(
                      fontSize: detailSize,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 4,
                  ),
                ),
              ],
            ),
    );
  }
}

class _InsightCardData {
  final IconData icon;
  final Color color;
  final ForecastInsight insight;
  const _InsightCardData(
      {required this.icon, required this.color, required this.insight});
}
