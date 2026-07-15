import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import '../providers/app_state_providers.dart';
import 'shared_ai_bot_painter.dart';

class SideNavRail extends ConsumerWidget {
  const SideNavRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);

    final items = [
      const _NavItem(icon: Icons.home_rounded, label: 'Home'),
      const _NavItem(icon: Icons.calendar_today_rounded, label: 'Forecast'),
      const _NavItem(icon: Icons.smart_toy_rounded, label: 'AI Bot', useCustomPainter: true),
      const _NavItem(icon: Icons.air_rounded, label: 'Environment'),
      const _NavItem(icon: Icons.settings_outlined, label: 'Settings'),
    ];

    return Container(
      width: 65,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        border: const Border(
          right: BorderSide(
            color: Color(0x0F000000),
            width: 1.5,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryBlue.withValues(alpha: 0.2),
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logo.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  Expanded(
                    child: Column(
                      children: items.asMap().entries.map((e) {
                        final index = e.key;
                        final item = e.value;
                        final isSelected = selectedIndex == index;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                          child: Tooltip(
                            message: item.label,
                            preferBelow: false,
                            waitDuration: const Duration(milliseconds: 400),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: AppRadius.custom(8),
                            ),
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => ref.read(navigationIndexProvider.notifier).selectIndex(index),
                                customBorder: const CircleBorder(),
                                hoverColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryBlue.withValues(alpha: 0.08)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryBlue.withValues(alpha: 0.15)
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: Center(
                                  child: item.useCustomPainter
                                      ? CustomPaint(
                                          size: const Size(22, 22),
                                          painter: AiBotPainter(),
                                        )
                                      : Icon(
                                          item.icon,
                                          size: 22,
                                          color: isSelected
                                              ? AppColors.primaryBlue
                                              : AppColors.textSecondary.withValues(alpha: 0.7),
                                        ),
                                ),
                              ),
                            ),
                          ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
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
