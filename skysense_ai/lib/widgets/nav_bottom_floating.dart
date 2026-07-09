import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/shadows/app_shadows.dart';
import 'package:skysense_ai/theme/gradients/app_gradients.dart';
import '../providers/app_state_providers.dart';
import 'shared_ai_bot_painter.dart';

class FloatingBottomNav extends ConsumerWidget {
  const FloatingBottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final selectedIndex = ref.watch(navigationIndexProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 800;

    final items = [
      const _NavItem(icon: Icons.home_rounded, label: 'Home'),
      const _NavItem(icon: Icons.calendar_today_rounded, label: 'Forecast'),
      const _NavItem(icon: Icons.smart_toy_rounded, label: 'AI Bot', useCustomPainter: true),
      const _NavItem(icon: Icons.air_rounded, label: 'Environment'),
      const _NavItem(icon: Icons.settings_outlined, label: 'Settings'),
    ];

    return Positioned(
      bottom: bottomPadding,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: ClipRRect(
        borderRadius: isMobile ? BorderRadius.zero : AppRadius.cardLarge,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 55,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              gradient: AppGradients.cardGlass,
              borderRadius: isMobile ? BorderRadius.zero : AppRadius.cardLarge,
              border: Border.all(
                color: AppColors.cardBorderColor,
                width: 1,
              ),
              boxShadow: AppShadows.soft,
            ),
              child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: items.asMap().entries.map((e) {
                final index = e.key;
                final item = e.value;
                final isSelected = selectedIndex == index;
                final color = isSelected
                    ? AppColors.primaryBlue
                    : AppColors.textSecondary.withValues(alpha: 0.7);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => ref.read(navigationIndexProvider.notifier).selectIndex(index),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (item.useCustomPainter)
                          CustomPaint(
                            size: const Size(26, 26),
                            painter: AiBotPainter(),
                          )
                        else
                          Icon(
                            item.icon,
                            size: 24,
                            color: color,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final bool useCustomPainter;
  const _NavItem({required this.icon, required this.label, this.useCustomPainter = false});
}
