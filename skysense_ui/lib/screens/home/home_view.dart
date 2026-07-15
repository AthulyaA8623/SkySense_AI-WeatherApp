import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import '../../widgets/home_search_bar.dart';
import '../../widgets/home_weather_card.dart';
import '../../widgets/forecast_hourly_list.dart';

class HomeView extends StatelessWidget {
  final bool isCompact;
  
  const HomeView({super.key, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          const HomeSearchBar(),
          const SizedBox(height: AppSpacing.lg),
          const HeroWeatherCard()
              .animate(delay: 50.ms)
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: AppSpacing.md),
          const HourlyForecastList(),
        ],
      ),
    );
  }
}
