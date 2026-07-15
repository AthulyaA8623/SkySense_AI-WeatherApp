import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'shared_glass_card.dart';

class HeroWeatherCard extends ConsumerWidget {
  const HeroWeatherCard({super.key});

  /// Returns an animated weather icon widget based on condition
  Widget _getAnimatedWeatherIcon(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return _AnimatedSunIcon();
      case WeatherCondition.partlyCloudy:
        return _AnimatedPartlyCloudyIcon();
      case WeatherCondition.rainy:
        return _AnimatedRainIcon();
      case WeatherCondition.cloudy:
        return _AnimatedCloudIcon();
      case WeatherCondition.snowy:
        return _AnimatedSnowIcon();
      case WeatherCondition.thunderstorm:
        return _AnimatedThunderstormIcon();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    final tempUnit = ref.watch(tempUnitProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width <= 1024;

    final content = isCompact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location info
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          weather.location,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${weather.stateName}, ${weather.country}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              formatTempRaw(weather.temp, tempUnit),
                              style: TextStyle(
                                fontSize: 64,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                height: 1.0,
                                letterSpacing: -2,
                              ),
                            ),
                            Text(
                              tempUnit == TempUnit.fahrenheit ? '°F' : '°C',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          weather.conditionText,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: _getAnimatedWeatherIcon(weather.condition),
                  ),
                ],
              ),
              const Divider(color: Color(0x0F000000), height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.arrow_upward_rounded, color: Colors.redAccent, size: 16),
                      Text(
                        '${weather.tempMax.round()}° ',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
                      ),
                      const Icon(Icons.arrow_downward_rounded, color: Colors.blueAccent, size: 16),
                      Text(
                        '${weather.tempMin.round()}°',
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
                      ),
                    ],
                  ),
                  Text(
                    'Feels like ${formatTemp(weather.feelsLike, tempUnit)}',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          )
        : Row(
            children: [
              // Left Column: Location, Temp, Condition
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primaryBlue,
                          size: 24,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                weather.location,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${weather.stateName}, ${weather.country}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatTempRaw(weather.temp, tempUnit),
                          style: TextStyle(
                            fontSize: 78,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            height: 1.0,
                            letterSpacing: -3,
                          ),
                        ),
                        Text(
                          tempUnit == TempUnit.fahrenheit ? '°F' : '°C',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weather.conditionText,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Middle Column: Weather Illustration
              Expanded(
                flex: 4,
                child: Center(
                  child: SizedBox(
                    width: 140,
                    height: 140,
                    child: _getAnimatedWeatherIcon(weather.condition),
                  ),
                ),
              ),

              // Right Column: Details (High/Low, Feels Like, Updated)
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          const Icon(Icons.arrow_upward_rounded, color: Colors.redAccent, size: 18),
                          Text(
                            '${weather.tempMax.round()}°C',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15),
                          ),
                          const SizedBox(width: 6),
                          const Text('High', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                          const SizedBox(width: 24),
                          const Icon(Icons.arrow_downward_rounded, color: Colors.blueAccent, size: 18),
                          Text(
                            '${weather.tempMin.round()}°C',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 15),
                          ),
                          const SizedBox(width: 6),
                          const Text('Low', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.thermostat_rounded, color: AppColors.textSecondary, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Feels like ${formatTemp(weather.feelsLike, tempUnit)}',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, color: AppColors.textSecondary, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          weather.isLoading ? 'Fetching data...' : 'Updated 8 min ago',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: AppSpacing.sm),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xl),
        child: content,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Animated Weather Icon Widgets
// ═══════════════════════════════════════════════════════════════════════════════

/// ☀️ Animated Sun — pulsing glow + slow rotation
class _AnimatedSunIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow pulse
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFB300).withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(begin: 0.85, end: 1.15, duration: 2000.ms, curve: Curves.easeInOut),

        // Sun icon with rotation
        const Icon(
          Icons.wb_sunny_rounded,
          color: Color(0xFFFFB300),
          size: 70,
        )
        .animate(onPlay: (c) => c.repeat())
        .rotate(duration: 8000.ms)
        .then()
        .shimmer(duration: 2000.ms, color: Colors.white24),
      ],
    );
  }
}

/// ⛅ Animated Partly Cloudy — Sun peeking behind a floating cloud
class _AnimatedPartlyCloudyIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Sun (top right)
        Positioned(
          top: 10,
          right: 15,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFB300).withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.9, end: 1.1, duration: 2500.ms, curve: Curves.easeInOut),

              const Icon(
                Icons.wb_sunny_rounded,
                color: Color(0xFFFFB300),
                size: 45,
              )
              .animate(onPlay: (c) => c.repeat())
              .rotate(duration: 10000.ms),
            ],
          ),
        ),

        // Front cloud (bottom left)
        Positioned(
          bottom: 15,
          left: 10,
          child: const Icon(
            Icons.cloud_rounded,
            color: Color(0xFF90A4AE), // Darker grey-blue
            size: 65,
            shadows: [
              Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
            ],
          )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveX(begin: -3, end: 3, duration: 4000.ms, curve: Curves.easeInOut)
          .moveY(begin: -1, end: 1, duration: 3000.ms, curve: Curves.easeInOut),
        ),
      ],
    );
  }
}

/// 🌧️ Animated Rain — bouncing cloud + falling drops
class _AnimatedRainIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Rain drops falling
        Positioned(
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.0 + i * 2),
                child: Icon(
                  Icons.water_drop,
                  color: AppColors.primaryLightBlue.withValues(alpha: 0.7),
                  size: 14,
                )
                .animate(
                  delay: (i * 200).ms,
                  onPlay: (c) => c.repeat(),
                )
                .slideY(begin: -2.5, end: 1.5, duration: 1200.ms, curve: Curves.easeIn)
                .fadeOut(begin: 1.0, duration: 1200.ms),
              );
            }),
          ),
        ),

        // Cloud icon
        const Icon(
          Icons.cloud_rounded,
          color: Color(0xFF546E7A), // Much darker storm-like blue-grey
          size: 65,
          shadows: [
            Shadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 5)),
          ],
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: -3, end: 3, duration: 2500.ms, curve: Curves.easeInOut),
      ],
    );
  }
}

/// ☁️ Animated Cloud — gentle float + opacity pulse
class _AnimatedCloudIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Back cloud (lighter, offset)
        Positioned(
          top: 15,
          left: 10,
          child: Icon(
            Icons.cloud_rounded,
            color: Colors.white.withValues(alpha: 0.8),
            size: 55,
          )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveX(begin: -5, end: 5, duration: 4000.ms, curve: Curves.easeInOut),
        ),

        // Front cloud (main)
        const Icon(
          Icons.cloud_rounded,
          color: Color(0xFF78909C), // Darker grey-blue for better contrast
          size: 70,
          shadows: [
            Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
          ],
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: -4, end: 4, duration: 3000.ms, curve: Curves.easeInOut)
        .moveX(begin: -2, end: 2, duration: 5000.ms, curve: Curves.easeInOut),
      ],
    );
  }
}

/// ❄️ Animated Snow — falling snowflakes + gentle cloud
class _AnimatedSnowIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Snowflakes falling
        Positioned(
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(4, (i) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.0 + i * 1.5),
                child: const Icon(
                  Icons.ac_unit_rounded,
                  color: Colors.white70,
                  size: 12,
                )
                .animate(
                  delay: (i * 300).ms,
                  onPlay: (c) => c.repeat(),
                )
                .slideY(begin: -3.0, end: 2.0, duration: 2000.ms, curve: Curves.easeIn)
                .rotate(duration: 3000.ms)
                .fadeOut(begin: 1.0, duration: 2000.ms),
              );
            }),
          ),
        ),

        // Cloud
        const Icon(
          Icons.cloud_rounded,
          color: Color(0xFF90A4AE), // Darker for snow contrast
          size: 60,
          shadows: [
            Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
          ],
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: -2, end: 2, duration: 2000.ms, curve: Curves.easeInOut),
      ],
    );
  }
}

/// ⛈️ Animated Thunderstorm — flashing lightning + rain + cloud
class _AnimatedThunderstormIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Lightning flash glow
        Positioned(
          bottom: 5,
          child: const Icon(
            Icons.bolt_rounded,
            color: Color(0xFFFFD600),
            size: 40,
          )
          .animate(onPlay: (c) => c.repeat())
          .fadeIn(duration: 100.ms)
          .then(delay: 100.ms)
          .fadeOut(duration: 100.ms)
          .then(delay: 1500.ms),
        ),

        // Rain drops
        Positioned(
          bottom: 0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 7.0 + i * 2),
                child: Icon(
                  Icons.water_drop,
                  color: AppColors.primaryLightBlue.withValues(alpha: 0.6),
                  size: 12,
                )
                .animate(
                  delay: (i * 250).ms,
                  onPlay: (c) => c.repeat(),
                )
                .slideY(begin: -2.0, end: 2.0, duration: 1000.ms, curve: Curves.easeIn)
                .fadeOut(begin: 1.0, duration: 1000.ms),
              );
            }),
          ),
        ),

        // Dark storm cloud
        const Icon(
          Icons.cloud_rounded,
          color: Color(0xFF37474F), // Very dark slate grey
          size: 65,
          shadows: [
            Shadow(color: Colors.black45, blurRadius: 15, offset: Offset(0, 6)),
          ],
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: -3, end: 3, duration: 1500.ms, curve: Curves.easeInOut)
        .shake(hz: 0.5, offset: const Offset(1, 0)),
      ],
    );
  }
}
