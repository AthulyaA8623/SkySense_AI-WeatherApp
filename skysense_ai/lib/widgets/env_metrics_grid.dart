import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/typography/app_typography.dart';

class WeatherDetailsGrid extends ConsumerWidget {
  const WeatherDetailsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(weatherProvider);
    final width = MediaQuery.sizeOf(context).width;

    int crossAxisCount = 2;
    double aspectRatio = 1.0;
    debugPrint('WeatherDetailsGrid - width: $width, crossAxisCount: $crossAxisCount');
    if (width > 1200) {
      crossAxisCount = 3;
      aspectRatio = 1.8; // Increased from 1.2 to reduce height
    } else if (width > 1024) {
      crossAxisCount = 2;
      aspectRatio = 1.8; // Increased from 1.4 to reduce height
    } else if (width >= 600) {
      crossAxisCount = 2;
      aspectRatio = 1.5; // Increased from 1.15 to reduce height
    }

    final cards = [
      _CardData(
        icon: Icons.water_drop_rounded,
        title: 'Humidity',
        value: '${w.humidity}%',
        subLabel: w.humidity < 30 ? 'Dry' : w.humidity > 70 ? 'Humid' : 'Comfortable',
        status: w.humidity < 30 ? 'Low' : w.humidity > 70 ? 'High' : 'Normal',
        recommendation: w.humidity < 30 ? 'Use moisturizer' : w.humidity > 70 ? 'Use dehumidifier' : 'Comfortable level',
        iconColor: AppColors.primaryBlue,
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue.withValues(alpha: 0.15), AppColors.primaryBlue.withValues(alpha: 0.05)],
        ),
      ),
      _CardData(
        icon: Icons.air_rounded,
        title: 'Wind Speed',
        value: '${w.windSpeed} km/h',
        subLabel: w.windSpeed < 10 ? 'Light' : w.windSpeed < 30 ? 'Moderate' : 'Strong',
        status: w.windSpeed < 10 ? 'Calm' : w.windSpeed < 30 ? 'Breezy' : 'Windy',
        recommendation: w.windSpeed < 10 ? 'Perfect for outdoor activities' : w.windSpeed < 30 ? 'Good for most activities' : 'Secure loose objects',
        iconColor: const Color(0xFF00ACC1),
        gradient: LinearGradient(
          colors: [const Color(0xFF00ACC1).withValues(alpha: 0.15), const Color(0xFF00ACC1).withValues(alpha: 0.05)],
        ),
      ),
      _CardData(
        icon: Icons.wb_sunny_rounded,
        title: 'UV Index',
        value: '${w.uvIndex}',
        subLabel: w.uvIndex < 3 ? 'Low' : w.uvIndex < 6 ? 'Moderate' : w.uvIndex < 8 ? 'High' : 'Very High',
        status: w.uvIndex < 3 ? 'Safe' : w.uvIndex < 6 ? 'Moderate' : w.uvIndex < 8 ? 'High' : 'Extreme',
        recommendation: w.uvIndex < 3 ? 'No protection needed' : w.uvIndex < 6 ? 'Wear sunscreen' : w.uvIndex < 8 ? 'Seek shade' : 'Avoid sun exposure',
        iconColor: const Color(0xFFFFB300),
        gradient: LinearGradient(
          colors: [const Color(0xFFFFB300).withValues(alpha: 0.15), const Color(0xFFFFB300).withValues(alpha: 0.05)],
        ),
      ),
      _CardData(
        icon: Icons.eco_rounded,
        title: 'Air Quality',
        value: '${w.airQuality == 'Good' ? 42 : w.airQuality == 'Excellent' ? 18 : 75}',
        subLabel: w.airQuality,
        status: w.airQuality,
        recommendation: w.airQuality == 'Good' ? 'Air quality is satisfactory' : w.airQuality == 'Excellent' ? 'Perfect for outdoor activities' : 'Limit outdoor activities',
        additionalData: [
          const MapEntry('PM2.5', '12'),
          const MapEntry('PM10', '24'),
          const MapEntry('O₃', '45'),
        ],
        iconColor: const Color(0xFF43A047),
        gradient: LinearGradient(
          colors: [const Color(0xFF43A047).withValues(alpha: 0.15), const Color(0xFF43A047).withValues(alpha: 0.05)],
        ),
      ),
      _CardData(
        icon: Icons.speed_rounded,
        title: 'Pressure',
        value: '${w.pressure} hPa',
        subLabel: w.pressure < 1000 ? 'Low' : w.pressure > 1025 ? 'High' : 'Normal',
        status: w.pressure < 1000 ? 'Low' : w.pressure > 1025 ? 'High' : 'Normal',
        recommendation: w.pressure < 1000 ? 'Storms possible' : w.pressure > 1025 ? 'Clear skies likely' : 'Stable conditions',
        iconColor: const Color(0xFF8E24AA),
        gradient: LinearGradient(
          colors: [const Color(0xFF8E24AA).withValues(alpha: 0.15), const Color(0xFF8E24AA).withValues(alpha: 0.05)],
        ),
      ),
      _CardData(
        icon: Icons.remove_red_eye_rounded,
        title: 'Visibility',
        value: '${w.visibility} km',
        subLabel: w.visibility < 5 ? 'Poor' : w.visibility < 10 ? 'Hazy' : 'Clear',
        status: w.visibility < 5 ? 'Limited' : w.visibility < 10 ? 'Reduced' : 'Excellent',
        recommendation: w.visibility < 5 ? 'Drive with caution' : w.visibility < 10 ? 'Use headlights' : 'Great visibility',
        iconColor: const Color(0xFF039BE5),
        gradient: LinearGradient(
          colors: [const Color(0xFF039BE5).withValues(alpha: 0.15), const Color(0xFF039BE5).withValues(alpha: 0.05)],
        ),
      ),
    ];

    debugPrint('WeatherDetailsGrid cards count: ${cards.length}');
    for (var card in cards) {
      debugPrint('Card: ${card.title}, subLabel: ${card.subLabel}');
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspectRatio,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemCount: cards.length,
      itemBuilder: (context, i) => _MetricCard(data: cards[i], delay: i * 50),
    );
  }
}

class _CardData {
  final IconData icon;
  final String title;
  final String value;
  final String? subLabel;
  final String? status;
  final String? recommendation;
  final List<MapEntry<String, String>>? additionalData;
  final Color iconColor;
  final Gradient gradient;

  const _CardData({
    required this.icon,
    required this.title,
    required this.value,
    required this.subLabel,
    this.status,
    this.recommendation,
    this.additionalData,
    required this.iconColor,
    required this.gradient,
  });
}

class _MetricCard extends StatelessWidget {
  final _CardData data;
  final int delay;
  const _MetricCard({required this.data, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: data.gradient,
        borderRadius: AppRadius.cardLarge,
        border: Border.all(
          color: data.iconColor.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: data.iconColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                data.icon,
                color: data.iconColor,
                size: 20,
              ),
            ),
            
            // Value and Status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    data.value,
                    style: AppTypography.heading3.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.0,
                    ),
                  ),
                  if (data.status != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      data.status!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: data.iconColor,
                      ),
                    ),
                  ],
                  if (data.recommendation != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      data.recommendation!,
                      style: TextStyle(
                        fontSize: 9,
                        color: AppColors.textPrimary,
                        height: 1.1,
                        fontWeight: FontWeight.w500,
                      ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    data.title,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            
            // Additional data if available - simplified
            if (data.additionalData != null && data.additionalData!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 2,
                children: data.additionalData!.take(2).map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      '${entry.key}: ${entry.value}',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: data.iconColor,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    ).animate(delay: delay.ms)
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOut);
  }
}
