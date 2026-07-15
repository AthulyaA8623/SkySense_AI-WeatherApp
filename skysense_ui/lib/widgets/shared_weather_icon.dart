import 'package:flutter/material.dart';
import '../core/utils/weather_utils.dart';
import '../providers/app_state_providers.dart';

/// Renders a weather icon for the given [conditionText] or [conditionCode].
///
/// If [conditionCode] is provided it takes precedence over [conditionText].
/// This ensures accurate mapping using WeatherAPI's condition codes.
class WeatherIconWidget extends StatelessWidget {
  const WeatherIconWidget({
    super.key,
    required this.conditionText,
    required this.isNight,
    this.size = 26,
    this.conditionCode,
  });

  final String conditionText;
  final bool isNight;
  final double size;
  final int? conditionCode;

  @override
  Widget build(BuildContext context) {
    // Determine the WeatherCondition using code when available.
    final WeatherCondition condition = conditionCode != null
        ? WeatherUtils.mapConditionCode(conditionCode!)
        : WeatherUtils.mapCondition(conditionText);

    // Special case: night + partly‑cloudy (or clear night) => stacked icons.
    if (isNight &&
        (condition == WeatherCondition.partlyCloudy ||
            condition == WeatherCondition.sunny)) {
      return _NightCloudStack(
        isPartlyCloudy: condition == WeatherCondition.partlyCloudy,
        size: size,
      );
    }

    // Normal case: render an emoji based on the condition (and night flag).
    final String emoji = conditionCode != null
        ? WeatherUtils.getWeatherEmojiFromCode(conditionCode!, isNight: isNight)
        : WeatherUtils.getWeatherEmoji(conditionText, isNight: isNight);
    return Text(
      emoji,
      style: TextStyle(fontSize: size),
    );
  }
}

/// Stacks a crescent moon emoji on top of a cloud emoji.
/// When [isPartlyCloudy] is false (clear night) it shows just the moon.
class _NightCloudStack extends StatelessWidget {
  const _NightCloudStack({
    required this.isPartlyCloudy,
    required this.size,
  });

  final bool isPartlyCloudy;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (!isPartlyCloudy) {
      // Clear night – single moon.
      return Text('🌙', style: TextStyle(fontSize: size));
    }

    final cloudSize = size * 1.1;
    final moonSize = size * 0.65;

    return SizedBox(
      width: cloudSize,
      height: cloudSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cloud at centre‑bottom.
          Positioned(
            bottom: 0,
            left: 0,
            child: Text('☁️', style: TextStyle(fontSize: cloudSize)),
          ),
          // Moon peeking from top‑left.
          Positioned(
            top: 0,
            left: cloudSize * 0.1,
            child: Text('🌙', style: TextStyle(fontSize: moonSize)),
          ),
        ],
      ),
    );
  }
}
