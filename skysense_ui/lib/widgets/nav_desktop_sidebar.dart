import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/typography/app_typography.dart';
import '../providers/app_state_providers.dart';
import 'shared_ai_bot_painter.dart';

class DesktopSidebar extends ConsumerWidget {
  const DesktopSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);

    final items = [
      const _SidebarItem(icon: Icons.home_rounded, label: 'Home'),
      const _SidebarItem(icon: Icons.calendar_today_rounded, label: 'Forecast'),
      const _SidebarItem(icon: Icons.smart_toy_rounded, label: 'AI Bot', useCustomPainter: true),
      const _SidebarItem(icon: Icons.air_rounded, label: 'Environment'),
      const _SidebarItem(icon: Icons.settings_outlined, label: 'Settings'),
    ];

    return Container(
      width: 260,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6), // Light theme transparent sidebar background
        border: const Border(
          right: BorderSide(
            color: Color(0x0F000000), // Very light dark border
            width: 1.5,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Title Logo
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryBlue.withValues(alpha: 0.2),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/logo.png',
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'SkySense AI',
                        style: AppTypography.heading3.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // Menu Items
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      itemCount: items.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final isSelected = selectedIndex == index;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => ref.read(navigationIndexProvider.notifier).selectIndex(index),
                            borderRadius: AppRadius.cardLarge,
                            hoverColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: AppRadius.cardLarge,
                                color: isSelected
                                    ? AppColors.primaryBlue.withValues(alpha: 0.08)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryBlue.withValues(alpha: 0.15)
                                      : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if (item.useCustomPainter)
                                    CustomPaint(
                                      size: const Size(20, 20),
                                      painter: AiBotPainter(),
                                    )
                                  else
                                    Icon(
                                      item.icon,
                                      color: isSelected
                                          ? AppColors.primaryBlue
                                          : AppColors.textSecondary.withValues(alpha: 0.7),
                                      size: 20,
                                    ),
                                  const SizedBox(width: 16),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.primaryBlue
                                          : AppColors.textSecondary,
                                      fontSize: 14,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const Spacer(),
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primaryBlue,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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

class _SidebarItem {
  final IconData icon;
  final String label;
  final bool useCustomPainter;
  const _SidebarItem({required this.icon, required this.label, this.useCustomPainter = false});
}
