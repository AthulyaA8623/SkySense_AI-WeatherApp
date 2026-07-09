import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';

class PrecipitationChart extends ConsumerWidget {
  const PrecipitationChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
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

    return Container(
      height: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: AppRadius.cardLarge,
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chance of Rain',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          Expanded(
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
                  final timeLabel = '$hour $ampm';
                  
                  // Add a minimum height of 4 to make the 0% bar barely visible
                  final barHeight = (h.chanceOfRain / 100) * 140;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${h.chanceOfRain}%',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 28,
                          height: barHeight < 4 ? 4 : barHeight,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF82B1FF), AppColors.primaryBlue],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          timeLabel,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UvChart extends ConsumerWidget {
  const UvChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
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

    return Container(
      height: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: AppRadius.cardLarge,
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'UV Index',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          Expanded(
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
                  final timeLabel = '$hour $ampm';

                  double maxUv = 12.0;
                  double displayUv = h.uvIndex > maxUv ? maxUv : h.uvIndex;

                  Color getUvColor(double uv) {
                    if (uv <= 2) return const Color(0xFF43A047); // Green
                    if (uv <= 5) return const Color(0xFFFDD835); // Yellow
                    if (uv <= 7) return const Color(0xFFFB8C00); // Orange
                    if (uv <= 10) return const Color(0xFFE53935); // Red
                    return const Color(0xFF8E24AA); // Purple
                  }

                  final barHeight = (displayUv / maxUv) * 140;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          h.uvIndex.toStringAsFixed(1),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: getUvColor(h.uvIndex)),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 28,
                          height: barHeight < 4 ? 4 : barHeight,
                          decoration: BoxDecoration(
                            color: getUvColor(h.uvIndex).withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          timeLabel,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
