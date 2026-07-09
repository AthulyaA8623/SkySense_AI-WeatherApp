import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hourly_weather.dart';
import '../providers/app_state_providers.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'shared_weather_icon.dart';

class HourlyForecastList extends ConsumerStatefulWidget {
  final double? customHeight;
  const HourlyForecastList({super.key, this.customHeight});

  @override
  ConsumerState<HourlyForecastList> createState() => _HourlyForecastListState();
}

class _HourlyForecastListState extends ConsumerState<HourlyForecastList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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

    // Responsive configuration - more aggressive mobile detection
    final isMobile = width < 800;
    debugPrint('HourlyForecastList - width: $width, isMobile: $isMobile');

    // Filter upcoming hours from live API data (next 24 hours only)
    final now = DateTime.now();
    final twentyFourHoursLater = now.add(const Duration(hours: 24));
    final upcomingHours = weatherState.hourly.where((h) {
      final hourTime = DateTime.tryParse(h.time.replaceAll(' ', 'T'));
      if (hourTime == null) return false;
      return hourTime.isAfter(now.subtract(const Duration(minutes: 59))) &&
             hourTime.isBefore(twentyFourHoursLater);
    }).toList();

    final List<HourlyWeatherModel> filteredHours = [];
    for (int i = 0; i < upcomingHours.length; i++) {
      if (interval == ForecastInterval.every2Hours) {
        if (i % 2 == 0) {
          filteredHours.add(upcomingHours[i]);
        }
      } else {
        filteredHours.add(upcomingHours[i]);
      }
    }

    if (filteredHours.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: AppRadius.cardLarge,
            border: Border.all(
              color: const Color(0x0F000000),
              width: 1,
            ),
          ),
          child: const Center(
            child: Text(
              'No hourly data available',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: AppRadius.cardLarge,
          border: Border.all(
            color: const Color(0x0F000000),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: const Text(
                'Hourly Forecast',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Horizontal Scrollable List
            Row(
              children: [
                if (!isMobile)
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 32, color: AppColors.textSecondary),
                    onPressed: () {
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(
                          (_scrollController.offset - 300).clamp(0.0, _scrollController.position.maxScrollExtent),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                  ),
                Expanded(
                  child: SizedBox(
                    height: 155, // Height to fit the cards and padding + scrollbar
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: !isMobile, // Always show scrollbar on desktop/tablet
                      thickness: 6,
                      radius: const Radius.circular(8),
                      child: ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.md, bottom: 12.0),
                        itemCount: filteredHours.length,
                        itemBuilder: (context, index) {
                          final f = filteredHours[index];
                          final isNow = index == 0;
                          final temp = tempUnit == TempUnit.celsius ? f.tempC : f.tempF;

                          // Determine if this hour is night time (approx.)
                          final hourDt = DateTime.tryParse(f.time.replaceAll(' ', 'T'));
                          final isNight = hourDt != null && (hourDt.hour >= 18 || hourDt.hour < 6);

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0),
                            child: AnimatedContainer(
                              width: 90, // Fixed width for each card
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isNow
                                    ? const Color(0xFFD2E8FF) // Active light blue background
                                    : Colors.white,
                                borderRadius: AppRadius.cardLarge,
                                border: Border.all(
                                  color: isNow
                                      ? AppColors.primaryBlue.withValues(alpha: 0.35)
                                      : const Color(0x0F000000),
                                  width: isNow ? 1.5 : 1.0,
                                ),
                                boxShadow: isNow
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primaryBlue.withValues(alpha: 0.08),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        )
                                      ]
                                    : [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.02),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        )
                                      ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _formatTime(f.time, isNow),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isNow ? FontWeight.w800 : FontWeight.w600,
                                      color: isNow
                                          ? AppColors.primaryBlue
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  WeatherIconWidget(
                                    conditionText: f.conditionText,
                                    isNight: isNight,
                                    size: 28,
                                  ),
                                  const SizedBox(height: 8),

                                  // Temperature
                                  Text(
                                    '${temp.round()}°',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (!isMobile)
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 32, color: AppColors.textSecondary),
                    onPressed: () {
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(
                          (_scrollController.offset + 300).clamp(0.0, _scrollController.position.maxScrollExtent),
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
    );
  }
}
