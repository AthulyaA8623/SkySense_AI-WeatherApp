import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_state_providers.dart';

/// A reusable glassmorphism container.
class GlassCard extends ConsumerWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry? borderRadius;
  final Color? color; // If null, derives color from weather
  final double? width;
  final double? height;
  final Color? glowColor;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 20.0,
    this.opacity = 0.75, // Higher opacity for light theme glassmorphism readability
    this.padding = const EdgeInsets.all(20.0),
    this.borderRadius,
    this.color,
    this.width,
    this.height,
    this.glowColor,
  });

  Color _getWeatherColor(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
      case WeatherCondition.partlyCloudy:
        return Colors.white; // Bright, clean glass
      case WeatherCondition.rainy:
        return const Color(0xFFE3F2FD); // Soft pastel blue glass
      case WeatherCondition.cloudy:
        return const Color(0xFFF1F5F9); // Soft slate/grey glass
      case WeatherCondition.snowy:
        return const Color(0xFFF0F9FF); // Crisp icy white glass
      case WeatherCondition.thunderstorm:
        return const Color(0xFFF3E8FF); // Soft pastel violet glass
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherProvider);
    final effectiveColor = color ?? _getWeatherColor(weatherState.condition);
    final radius = borderRadius ?? BorderRadius.circular(24);

    return ClipRRect(
      borderRadius: radius as BorderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: effectiveColor.withValues(alpha: opacity),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5), // Soft white border rim
              width: 1.5,
            ),
            boxShadow: glowColor != null
                ? [
                    BoxShadow(
                      color: glowColor!.withValues(alpha: 0.15),
                      blurRadius: 20,
                      spreadRadius: 0,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: child,
        ),
      ),
    );
  }
}
