import 'package:flutter/material.dart';
import '../../providers/app_state_providers.dart';

class AppGradients {
  static RadialGradient getBackgroundGradient(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color(0xFFE0F2FE), // Very light sky blue
            Color(0xFFBAE6FD), // Light sky blue
            Color(0xFF93C5FD), // Pastel sky blue
            Color(0xFFF8FAFC), // Soft white bottom
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
      case WeatherCondition.partlyCloudy:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color(0xFFE0F2FE),
            Color(0xFFBAE6FD),
            Color(0xFF93C5FD),
            Color(0xFFF8FAFC),
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
      case WeatherCondition.rainy:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color(0xFFE2E8F0), // Light grey
            Color(0xFFCBD5E1), // Soft grey-blue
            Color(0xFF94A3B8), // Slate grey
            Color(0xFFF1F5F9), // Soft white
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
      case WeatherCondition.cloudy:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color.fromARGB(255, 152, 172, 192), // Very light slate
            Color.fromARGB(255, 126, 153, 189), // Light slate
            Color.fromARGB(255, 158, 192, 233), // Grey-blue
            Color.fromARGB(255, 218, 230, 243), // Soft white
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
      case WeatherCondition.snowy:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color(0xFFF0F9FF), // Icy light
            Color(0xFFE0F2FE), // Pale sky
            Color(0xFFBAE6FD), // Soft blue
            Color(0xFFF8FAFC), // White
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
      case WeatherCondition.thunderstorm:
        return const RadialGradient(
          center: Alignment(0.3, -0.6),
          radius: 1.5,
          colors: [
            Color(0xFFF3E8FF), // Light purple
            Color(0xFFE9D5FF), // Soft violet
            Color(0xFFC084FC), // Pastel purple
            Color(0xFFF1F5F9), // Soft white
          ],
          stops: [0.0, 0.4, 0.8, 1.0],
        );
    }
  }

  // Premium Glassmorphic Card Gradients (Light theme)
  static final LinearGradient cardGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: 0.85),
      Colors.white.withValues(alpha: 0.65),
    ],
    stops: const [0.0, 1.0],
  );

  static final LinearGradient cardGlassAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFFE0F2FE).withValues(alpha: 0.9), // Very light soft blue
      const Color(0xFFBAE6FD).withValues(alpha: 0.8),
    ],
  );
}
