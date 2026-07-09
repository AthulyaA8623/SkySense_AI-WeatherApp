import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'shared_glass_card.dart';
import 'shared_weather_icon.dart';

class DailyForecastList extends ConsumerWidget {
  const DailyForecastList({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
    final tempUnit = ref.watch(tempUnitProvider);
    final daily = weatherState.daily;

    if (weatherState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (daily.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No forecast data available',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title removed from list items to match Tabbed Page mockup structure
          ...daily.asMap().entries.map((entry) {
            final i = entry.key;
            final f = entry.value;
            
            final minT = tempUnit == TempUnit.celsius ? f.minTempC : f.minTempF;
            final maxT = tempUnit == TempUnit.celsius ? f.maxTempC : f.maxTempF;

            // Determine night mode for this day (only for today)
            final today = DateTime.now();
            final dayDt = DateTime.tryParse(f.date);
            final isNight = dayDt != null &&
                dayDt.day == today.day &&
                (today.hour >= 18 || today.hour < 6);

            final cardContent = isCompact
                ? Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                i == 0 ? 'Today' : _formatDay(f.date).substring(0, 3),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                _formatDate(f.date),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              WeatherIconWidget(
                                conditionText: f.conditionText,
                                isNight: isNight,
                                size: 24,
                                conditionCode: f.conditionCode,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                f.conditionText,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(color: Color(0x0F000000), height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text('${maxT.round()}°', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                              const Text(' / ', style: TextStyle(color: AppColors.textMuted)),
                              Text('${minT.round()}°', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                              const SizedBox(width: 6),
                              const Text('High/Low', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(Icons.water_drop_outlined, color: AppColors.primaryBlue, size: 14),
                              const SizedBox(width: 2),
                              Text(
                                '${f.chanceOfRain}%',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(width: 6),
                              const Text('Precip.', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      // Day & Date
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              i == 0 ? 'Today' : _formatDay(f.date),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              _formatDate(f.date),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Icon & Weather condition
                      Expanded(
                        flex: 5,
                        child: Row(
                          children: [
                            WeatherIconWidget(
                              conditionText: f.conditionText,
                              isNight: isNight,
                              size: 28,
                              conditionCode: f.conditionCode,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                f.conditionText,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // High / Low temperatures
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${maxT.round()}°',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.redAccent,
                                  ),
                                ),
                                const Text(
                                  '  /  ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Text(
                                  '${minT.round()}°',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'High / Low',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Precipitation
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.water_drop_outlined,
                                  color: AppColors.primaryBlue,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${f.chanceOfRain}%',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Precipitation',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: SizedBox(
                height: 130,
                child: GlassCard(
                  blur: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  borderRadius: BorderRadius.circular(20),
                  child: cardContent,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
