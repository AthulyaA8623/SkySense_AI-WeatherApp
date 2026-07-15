import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/typography/app_typography.dart';
import '../../providers/app_state_providers.dart';

class SettingsView extends ConsumerWidget {
  final bool isCompact;

  const SettingsView({super.key, required this.isCompact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tempUnit = ref.watch(tempUnitProvider);
    final interval = ref.watch(forecastIntervalProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              'Settings',
              style: AppTypography.heading3.copyWith(
                  fontSize: 24,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Temperature Unit Card
          _buildSettingsCard(
            title: 'Temperature Unit',
            icon: Icons.thermostat_rounded,
            child: RadioGroup<TempUnit>(
              groupValue: tempUnit,
              onChanged: (val) {
                if (val != null) {
                  ref.read(tempUnitProvider.notifier).setUnit(val);
                }
              },
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: RadioListTile<TempUnit>(
                      value: TempUnit.celsius,
                      title: const Text('Celsius (°C)',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      activeColor: AppColors.primaryBlue,
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: RadioListTile<TempUnit>(
                      value: TempUnit.fahrenheit,
                      title: const Text('Fahrenheit (°F)',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      activeColor: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Forecast Interval Card
          _buildSettingsCard(
            title: 'Forecast Interval',
            icon: Icons.history_toggle_off_rounded,
            child: RadioGroup<ForecastInterval>(
              groupValue: interval,
              onChanged: (val) {
                if (val != null) {
                  ref.read(forecastIntervalProvider.notifier).setInterval(val);
                }
              },
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: RadioListTile<ForecastInterval>(
                      value: ForecastInterval.every1Hour,
                      title: const Text('Every 1 Hour',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      activeColor: AppColors.primaryBlue,
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: RadioListTile<ForecastInterval>(
                      value: ForecastInterval.every2Hours,
                      title: const Text('Every 2 Hours',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600)),
                      activeColor: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // About Card
          _buildSettingsCard(
            title: 'About',
            icon: Icons.info_rounded,
            child: Column(
              children: [
                _buildSettingsOption(
                  title: 'Version',
                  subtitle: '1.0.0',
                  icon: null,
                  onTap: () {},
                ),
                _buildSettingsOption(
                  title: 'Privacy Policy',
                  icon: Icons.arrow_forward_ios_rounded,
                  onTap: () {},
                ),
                _buildSettingsOption(
                  title: 'Terms of Service',
                  icon: Icons.arrow_forward_ios_rounded,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsOption({
    required String title,
    String? subtitle,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        title: Text(title,
            style: const TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12))
            : null,
        trailing: icon != null
            ? Icon(icon, size: 16, color: AppColors.textSecondary)
            : null,
        onTap: onTap,
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: AppRadius.cardLarge,
        border: Border.all(color: const Color(0x0F000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primaryBlue, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
