// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/gradients/app_gradients.dart';
import '../../providers/app_state_providers.dart';
import '../../widgets/nav_bottom_floating.dart';
import '../../widgets/nav_side_rail.dart';
import '../../widgets/nav_desktop_sidebar.dart';
import '../../widgets/responsive_layout.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';

// Import new views
import '../home/home_view.dart';
import '../forecast/forecast_view.dart';
import '../environment/environment_view.dart';
import '../chatbot/chatbot_view.dart';
import '../settings/settings_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIndex = ref.watch(navigationIndexProvider);
    final weather = ref.watch(weatherProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppGradients.getBackgroundGradient(weather.condition),
        ),
        child: ResponsiveLayout(
          mobile: _buildMobileLayout(context, activeIndex),
          tablet: _buildTabletLayout(context, activeIndex),
          desktop: _buildDesktopLayout(context, activeIndex),
        ),
      ),
    );
  }

  // 📱 Mobile layout (Bottom nav + single column scrollable content)
  Widget _buildMobileLayout(BuildContext context, int activeIndex) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final navBarHeight = 60.0;

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: activeIndex == 1
                ? ForecastView(
                    isCompact: true,
                    bottomInset: navBarHeight + bottomPadding + 20,
                  )
                : activeIndex == 2
                    ? Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom > 0
                              ? 0
                              : navBarHeight + bottomPadding + 20,
                        ),
                        child: const ChatbotView(),
                      )
                    : SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: navBarHeight + bottomPadding + 20),
                        child: _buildSubView(context, activeIndex, isCompact: true),
                      ),
          ),
          Positioned(
            bottom: bottomPadding,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: const FloatingBottomNav()
                .animate(delay: 100.ms)
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.5, end: 0, curve: Curves.easeOut),
          ),
        ],
      ),
    );
  }

  // 📲 Tablet layout (Left navigation rail + content body)
  Widget _buildTabletLayout(BuildContext context, int activeIndex) {
    return Stack(
      children: [
        Row(
          children: [
            const SideNavRail(),
            Expanded(
              child: SafeArea(
                child: activeIndex == 1
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 800),
                          child: const Padding(
                            padding: EdgeInsets.all(AppSpacing.xxl),
                            child: ForecastView(isCompact: false),
                          ),
                        ),
                      )
                    : activeIndex == 2
                        ? Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 800),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  AppSpacing.xxl,
                                  AppSpacing.xxl,
                                  AppSpacing.xxl,
                                  MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : AppSpacing.xxl,
                                ),
                                child: const ChatbotView(),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 800),
                                child: _buildSubView(context, activeIndex, isCompact: false),
                              ),
                            ),
                          ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 🖥 Desktop layout (Permanent sidebar + wide centered content body)
  Widget _buildDesktopLayout(BuildContext context, int activeIndex) {
    return Stack(
      children: [
        Row(
          children: [
            const DesktopSidebar(),
            Expanded(
              child: SafeArea(
                child: activeIndex == 1
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
                            child: ForecastView(isCompact: false),
                          ),
                        ),
                      )
                    : activeIndex == 2
                        ? Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1200),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  40.0,
                                  32.0,
                                  40.0,
                                  MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : 32.0,
                                ),
                                child: const ChatbotView(),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 32.0),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 1200),
                                child: _buildSubView(context, activeIndex, isCompact: false),
                              ),
                            ),
                          ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Sub view controller based on index
  Widget _buildSubView(BuildContext context, int index, {required bool isCompact}) {
    switch (index) {
      case 0:
        return HomeView(isCompact: isCompact);
      case 1:
        return ForecastView(isCompact: isCompact);
      case 2:
        return const ChatbotView();
      case 3:
        return EnvironmentView(isCompact: isCompact);
      case 4:
        return SettingsView(isCompact: isCompact);
      default:
        return HomeView(isCompact: isCompact);
    }
  }
}
