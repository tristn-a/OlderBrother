import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'home.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // ===========================================================================
  // ADJUSTABLE TIMINGS (Fine-tune these values to adjust pacing)
  // ===========================================================================
  final Duration companyFadeInDuration = const Duration(milliseconds: 600);
  final Duration companyHoldDuration = const Duration(milliseconds: 800);
  final Duration companyFadeOutDuration = const Duration(milliseconds: 500);

  final Duration titleFadeInDuration = const Duration(milliseconds: 600);
  final Duration titleHoldBeforeBanners = const Duration(milliseconds: 400);

  final Duration banner1DropDuration = const Duration(milliseconds: 350);
  final Duration delayBetweenBanners = const Duration(milliseconds: 450);
  final Duration banner2DropDuration = const Duration(milliseconds: 350);

  final Duration impactShakeDuration = const Duration(milliseconds: 320);
  final Duration finalHoldBeforeHome = const Duration(milliseconds: 1200);
  // ===========================================================================

  // Animation states
  double _companyOpacity = 0.0;
  Duration _currentCompanyFadeDuration = Duration.zero;

  double _titleOpacity = 0.0;

  bool _showBanner1 = false; // "the cooler"
  bool _showBanner2 = false; // "How to be"

  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: impactShakeDuration,
    );
    _runSplashSequence();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerImpactShake() {
    _shakeController.forward(from: 0.0);
  }

  Future<void> _runSplashSequence() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    // 1. Fade IN Company Logo & Name
    setState(() {
      _currentCompanyFadeDuration = companyFadeInDuration;
      _companyOpacity = 1.0;
    });
    await Future.delayed(companyFadeInDuration + companyHoldDuration);
    if (!mounted) return;

    // 2. Fade OUT Company Logo & Name
    setState(() {
      _currentCompanyFadeDuration = companyFadeOutDuration;
      _companyOpacity = 0.0;
    });
    await Future.delayed(companyFadeOutDuration);
    if (!mounted) return;

    // 3. Fade IN "Older Brother" and hold
    setState(() {
      _titleOpacity = 1.0;
    });
    await Future.delayed(titleFadeInDuration + titleHoldBeforeBanners);
    if (!mounted) return;

    // 4. Shoot & slam Banner 1 ("the cooler") right above "Older Brother"
    setState(() {
      _showBanner1 = true;
    });
    // Trigger screen shake right as the banner hits scale 1.0
    await Future.delayed(
      Duration(
        milliseconds: (banner1DropDuration.inMilliseconds * 0.75).round(),
      ),
    );
    if (!mounted) return;
    _triggerImpactShake();

    await Future.delayed(
      Duration(
            milliseconds: (banner1DropDuration.inMilliseconds * 0.25).round(),
          ) +
          delayBetweenBanners,
    );
    if (!mounted) return;

    // 5. Shoot & slam Banner 2 ("How to be") right above "the cooler"
    setState(() {
      _showBanner2 = true;
    });
    await Future.delayed(
      Duration(
        milliseconds: (banner2DropDuration.inMilliseconds * 0.75).round(),
      ),
    );
    if (!mounted) return;
    _triggerImpactShake();

    await Future.delayed(
      Duration(
            milliseconds: (banner2DropDuration.inMilliseconds * 0.25).round(),
          ) +
          finalHoldBeforeHome,
    );
    if (!mounted) return;

    // 6. Transition into the main app
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const NavigationExample(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121218) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          // Damped oscillation for an obvious physical impact
          final double progress = _shakeController.value;
          final double decay = 1.0 - progress;
          final double offsetX =
              math.sin(progress * math.pi * 6) * 14.0 * decay;
          final double offsetY =
              math.cos(progress * math.pi * 4) * 10.0 * decay;

          return Transform.translate(
            offset: Offset(offsetX, offsetY),
            child: child,
          );
        },
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // ===============================================================
              // STAGE 1: Creating Company Logo & Name
              // ===============================================================
              AnimatedOpacity(
                opacity: _companyOpacity,
                duration: _currentCompanyFadeDuration,
                curve: Curves.easeInOut,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/KiwiDrivers.png', width: 200, height: 200),
                    const SizedBox(height: 16),
                    Text(
                      "DrivingKiwis",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.0,
                      ),
                    ),
                  ],
                ),
              ),

              // ===============================================================
              // STAGES 2, 3, 4: Vertically Stacked Title + Impact Banners
              // ===============================================================
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // 1. BOTTOM LAYER: Main App Title ("Older Brother")
                  Transform.translate(
                    offset: const Offset(0, 56), // Pushes title down below banners
                    child: AnimatedOpacity(
                      opacity: _titleOpacity,
                      duration: titleFadeInDuration,
                      curve: Curves.easeIn,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          "Older Brother",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 54,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. MIDDLE LAYER: Banner 1 ("the cooler")
                  Transform.translate(
                    offset: const Offset(0, -34), // Positioned right above "Older Brother"
                    child: AnimatedScale(
                      scale: _showBanner1 ? 2.0 : 6.8,
                      duration: banner1DropDuration,
                      curve: Curves.easeInExpo,
                      child: AnimatedOpacity(
                        opacity: _showBanner1 ? 1.0 : 0.0,
                        duration: Duration(
                          milliseconds: (banner1DropDuration.inMilliseconds * 0.4)
                              .round(),
                        ),
                        child: Transform.rotate(
                          angle: 3 * math.pi / 180,
                          child: _buildBanner(
                            text: "the cooler",
                            backgroundColor: const Color(0xff6b63ff),
                            textColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. TOP LAYER (Renders Last): Banner 2 ("How to be")
                  Transform.translate(
                    offset: const Offset(0, -102), // Slightly higher, overlapping "the cooler"
                    child: AnimatedScale(
                      scale: _showBanner2 ? 2.0 : 6.8,
                      duration: banner2DropDuration,
                      curve: Curves.easeInExpo,
                      child: AnimatedOpacity(
                        opacity: _showBanner2 ? 1.0 : 0.0,
                        duration: Duration(
                          milliseconds: (banner2DropDuration.inMilliseconds * 0.4)
                              .round(),
                        ),
                        child: Transform.rotate(
                          angle: -4 * math.pi / 180,
                          child: _buildBanner(
                            text: "How to be",
                            backgroundColor: Colors.amber.shade400,
                            textColor: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner({
    required String text,
    required Color backgroundColor,
    required Color textColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? Colors.white : Colors.black, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.6 : 0.32),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 24,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
