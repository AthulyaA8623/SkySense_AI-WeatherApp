import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/shared_ai_bot_painter.dart';
import '../../widgets/shared_weather_icon_painters.dart';
import '../home/home_screen.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import '../../providers/weather_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch weather data during splash so it's ready when home loads
    Future.microtask(() {
      ref.read(weatherProvider.notifier).fetchWeatherForCurrentLocation();
    });
    // Navigate to home immediately after full animation sequence (5600ms)
    Future.delayed(const Duration(milliseconds: 5600), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) => const HomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Calculate a responsive scale based on the shortest screen side
    // 400 is the baseline width where the original hardcoded sizes look perfect (like an iPhone 12/13/14)
    double scale = size.shortestSide / 400.0;
    if (scale > 1.6) scale = 1.6; // Cap scale for large tablets/desktops so it doesn't look monstrous
    if (scale < 0.6) scale = 0.6; // Floor scale for very small phones

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.c_ff0b1628, // Deep navy
              AppColors.c_ff162544,
              AppColors.c_ff0b1628,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── FULL SCREEN EFFECTS ────────────────────────────────────────────

            // Background star particles
            ...List.generate(20, (i) {
              final rng = (i * 137 + 29) % 100;
              final left = (rng * 3.7) % 100;
              final top = (rng * 2.3 + i * 11) % 100;
              final sz = 1.5 + (rng % 3);
              return Positioned(
                left: size.width * left / 100,
                top: size.height * top / 100,
                child: Container(
                  width: sz,
                  height: sz,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3 + (rng % 40) / 100),
                    shape: BoxShape.circle,
                  ),
                )
                .animate(
                  onPlay: (c) => c.repeat(reverse: true),
                  delay: (i * 200).ms,
                )
                .fadeIn(duration: 1500.ms)
                .fadeOut(duration: 1500.ms),
              );
            }),

            // 0. Thunder Flash (Full Screen)
            Container(width: double.infinity, height: double.infinity, color: Colors.white)
              .animate(delay: 4100.ms)
              .fadeIn(duration: 50.ms).then()
              .fadeOut(duration: 100.ms).then()
              .fadeIn(duration: 50.ms).then()
              .fadeOut(duration: 400.ms),

            // 1.5 Storm Dimming (Full Screen)
            Container(
              width: double.infinity, height: double.infinity,
              color: Colors.black.withValues(alpha: 0.65),
            )
            .animate(delay: 2500.ms)
            .fadeIn(duration: 800.ms)
            .then(delay: 800.ms)
            .fadeOut(duration: 200.ms),

            // ── CENTRAL SCALED EFFECTS ─────────────────────────────────────────
            Transform.scale(
              scale: scale,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // 1. Sun
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20, right: 20),
                    child: const SizedBox(
                      width: 110, height: 110,
                      child: CustomPaint(painter: SunPainter()),
                    )
                    .animate(onPlay: (c) => c.repeat())
                    .rotate(duration: 12000.ms)
                    .animate()
                    .slideX(begin: -1.0, end: 0.2, duration: 1000.ms, curve: Curves.easeOut)
                    .fadeIn(duration: 800.ms)
                    .then(delay: 500.ms)
                    .slide(begin: Offset.zero, end: const Offset(-0.2, 0.2), duration: 800.ms, curve: Curves.easeInOut)
                    .fadeOut(duration: 500.ms),
                  ),

                  // 2. Rain drops
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 40),
                        child: Container(
                          width: 4, height: 20,
                          decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        )
                        .animate(
                          delay: 3300.ms + (i * 100).ms,
                          onPlay: (c) => c.repeat(),
                        )
                        .fadeIn(duration: 200.ms)
                        .slideY(begin: 0, end: 28, duration: 750.ms, curve: Curves.easeIn)
                        .fadeOut(duration: 200.ms),
                      );
                    }),
                  )
                  .animate(delay: 4400.ms)
                  .fadeOut(duration: 300.ms),

                  // 3. Lightning glow
                  Container(
                    width: 300, height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Colors.white.withValues(alpha: 0.9), Colors.transparent],
                        stops: const [0.1, 1.0],
                      ),
                    ),
                  )
                  .animate(delay: 4100.ms)
                  .fadeIn(duration: 50.ms)
                  .scale(begin: const Offset(0.5, 0.5), end: const Offset(1.5, 1.5), duration: 150.ms)
                  .then(delay: 100.ms)
                  .fadeOut(duration: 400.ms),

                  // 5. Cloud & Inner Flash
                  SizedBox(
                    width: 140, height: 130,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 120, height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.95),
                                blurRadius: 60,
                                spreadRadius: 40,
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 3750.ms)
                        .fadeIn(duration: 50.ms)
                        .fadeOut(duration: 100.ms)
                        .then(delay: 50.ms)
                        .fadeIn(duration: 50.ms)
                        .fadeOut(duration: 150.ms),

                        const CustomPaint(painter: RainCloudPainter(showRain: false), size: Size(150, 140))
                          .animate(delay: 2500.ms)
                          .tint(color: AppColors.c_ff3e7b99, duration: 800.ms)
                          .then(delay: 800.ms)
                          .tint(color: Colors.white, duration: 50.ms),
                      ],
                    ),
                  )
                  .animate(delay: 1500.ms)
                  .slideX(begin: 1.5, end: 0, duration: 800.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 800.ms)
                  .then(delay: 1500.ms)
                  .shake(duration: 300.ms, hz: 6)
                  .then()
                  .fadeOut(duration: 150.ms),

                  // 6. AI Bot + 4 Season Thinking Bubbles
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: 0, left: 0,
                              child: _thinkingBubble(
                                painter: const RainCloudPainter(),
                                tailDirection: _TailDir.bottomRight,
                              )
                              .animate(delay: 5000.ms)
                              .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                                     curve: Curves.elasticOut, duration: 800.ms)
                              .fadeIn(duration: 300.ms),
                            ),
                            Positioned(
                              top: 0, right: 0,
                              child: _thinkingBubble(
                                painter: const SunPainter(),
                                tailDirection: _TailDir.bottomLeft,
                              )
                              .animate(delay: 5000.ms)
                              .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                                     curve: Curves.elasticOut, duration: 800.ms)
                              .fadeIn(duration: 300.ms),
                            ),
                            Positioned(
                              bottom: 0, left: 0,
                              child: _thinkingBubble(
                                painter: const AutumnLeafPainter(),
                                tailDirection: _TailDir.topRight,
                              )
                              .animate(delay: 5000.ms)
                              .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                                     curve: Curves.elasticOut, duration: 800.ms)
                              .fadeIn(duration: 300.ms),
                            ),
                            Positioned(
                              bottom: 0, right: 0,
                              child: _thinkingBubble(
                                painter: const SnowflakePainter(),
                                tailDirection: _TailDir.topLeft,
                              )
                              .animate(delay: 5000.ms)
                              .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                                     curve: Curves.elasticOut, duration: 800.ms)
                              .fadeIn(duration: 300.ms),
                            ),
                            SizedBox(
                              width: 50,
                              height: 50,
                              child: CustomPaint(painter: AiBotPainter()),
                            )
                            .animate(
                              delay: 4100.ms,
                              onPlay: (c) => c.repeat(reverse: true),
                            )
                            .slideY(begin: -0.04, end: 0.04, duration: 1800.ms, curve: Curves.easeInOutSine),
                          ],
                        ),
                      )
                      .animate(delay: 4100.ms)
                      .scale(begin: const Offset(0, 0), end: const Offset(1, 1),
                             duration: 900.ms, curve: Curves.elasticOut)
                      .fadeIn(duration: 400.ms),

                      const SizedBox(height: 24),
                      const Text(
                        'SkySense AI',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 3,
                          shadows: [
                            Shadow(color: AppColors.c_ff00b0ff, blurRadius: 20),
                            Shadow(color: AppColors.c_ff00b0ff, blurRadius: 40),
                          ],
                        ),
                      )
                      .animate(delay: 5000.ms)
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: 0.5, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Thinking Bubble Builder ─────────────────────────────────────────────
  Widget _thinkingBubble({
    required CustomPainter painter,
    required _TailDir tailDirection,
  }) {
    // Small trailing dots (like a comic thinking bubble)
    final dotAlign = tailDirection;
    final dot1Offset = _dotOffset(dotAlign, 1);
    final dot2Offset = _dotOffset(dotAlign, 2);

    return SizedBox(
      width: 60,
      height: 50,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Small dot #1 (closest to bot)
          Positioned(
            left: dot2Offset.dx,
            top: dot2Offset.dy,
            child: Container(
              width: 4, height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.c_ffd6ecff, AppColors.c_ffa8d4ff],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c_ff64b5f6.withValues(alpha: 0.4),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),

          // Small dot #2
          Positioned(
            left: dot1Offset.dx,
            top: dot1Offset.dy,
            child: Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.c_ffd6ecff, AppColors.c_ffa8d4ff],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c_ff64b5f6.withValues(alpha: 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),

          // Main oval bubble
          Positioned(
            left: 0, top: 0,
            child: Container(
              width: 60,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.c_ffe3f2fd, AppColors.c_ffbbdefb, AppColors.c_ff90caf9],
                ),
                borderRadius: BorderRadius.circular(30), // Fully rounded to make an oval shape
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c_ff42a5f5.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(6),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Bright inner glow for icon visibility
                  Container(
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.9),
                          blurRadius: 14,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                  ),
                  // Weather icon
                  SizedBox(width: 35, height: 35, child: CustomPaint(painter: painter)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Dot offset helper for thinking bubble tail dots ─────────────────────
  Offset _dotOffset(_TailDir dir, int dotIndex) {
    // dot 1 = closer to bubble, dot 2 = closer to center (bot)
    switch (dir) {
      case _TailDir.bottomRight:
        return dotIndex == 1
            ? const Offset(52, 40)  // near bubble bottom-right
            : const Offset(62, 50); // further toward center
      case _TailDir.bottomLeft:
        return dotIndex == 1
            ? const Offset(6, 40)
            : const Offset(-4, 50);
      case _TailDir.topRight:
        return dotIndex == 1
            ? const Offset(52, 4)
            : const Offset(62, -6);
      case _TailDir.topLeft:
        return dotIndex == 1
            ? const Offset(6, 4)
            : const Offset(-4, -6);
    }
  }
}

enum _TailDir { topLeft, topRight, bottomLeft, bottomRight }
