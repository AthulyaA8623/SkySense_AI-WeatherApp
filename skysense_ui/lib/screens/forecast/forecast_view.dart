import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/typography/app_typography.dart';
import '../../widgets/forecast_daily_list.dart';
import '../../widgets/forecast_hourly_list.dart';
import '../../widgets/forecast_charts.dart';

class ForecastView extends ConsumerStatefulWidget {
  final bool isCompact;
  // Extra bottom padding to reserve space for the floating nav bar, since
  // this view now manages its own scrolling.
  final double bottomInset;
  const ForecastView({super.key, required this.isCompact, this.bottomInset = 0});

  @override
  ConsumerState<ForecastView> createState() => _ForecastViewState();
}

class _ForecastViewState extends ConsumerState<ForecastView> {
  int _activeTab = 0;

  static const _tabLabels = ['7-Day', 'Hourly', 'Precipitation', 'UV'];

  Widget _buildTabBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x0F000000)),
            ),
            child: Row(
              children: List.generate(_tabLabels.length, (index) {
                final isSelected = _activeTab == index;
                return Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _activeTab = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      hoverColor: AppColors.primaryBlue.withValues(alpha: 0.1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primaryBlue.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                )
                              ]
                            : null,
                      ),
                      child: Text(
                        _tabLabels[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  static const double _tabBarHeight = 16 + 8 + 20 + 16;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Title
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: AppSpacing.md),
            child: Text(
              'Detailed Forecast',
              style: AppTypography.heading3.copyWith(
                fontSize: 22,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        // Tab pill bar
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyTabBarDelegate(
            height: _tabBarHeight,
            child: _buildTabBar(),
          ),
        ),

        // Dynamic view switcher
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, AppSpacing.lg, 16, widget.bottomInset),
          sliver: SliverToBoxAdapter(
            child: _buildTabContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent() {
    if (_activeTab == 0) {
      return const DailyForecastList();
    } else if (_activeTab == 1) {
      return const HourlyForecastList(customHeight: 530);
    } else if (_activeTab == 2) {
      return const PrecipitationChart();
    } else {
      return const UvChart();
    }
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  _StickyTabBarDelegate({required this.height, required this.child});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
