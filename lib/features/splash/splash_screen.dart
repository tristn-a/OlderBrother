import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../home.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasNavigated = false;

  // Stage 1: Company logo & name (0.00 -> 0.34)
  late final Animation<double> _companyOpacity;
  late final Animation<Offset> _companySlide;

  // Stage 2: Base title "Older Brother" (0.36 -> 0.52)
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;

  // Stage 3a: Pencil emerges upward from behind "Older Brother" (0.52 -> 0.64)
  late final Animation<double> _pencilRise;

  // Stage 3b: Pencil glides left -> right while revealing text (0.64 -> 0.85)
  late final Animation<double> _writeProgress;

  // Stage 3c: Pencil lifts & fades out after finishing (0.85 -> 0.93)
  late final Animation<double> _pencilExitOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    _companyOpacity =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(
              begin: 0.0,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
            weight: 28,
          ),
          TweenSequenceItem(tween: ConstantTween(1.0), weight: 42),
          TweenSequenceItem(
            tween: Tween(
              begin: 1.0,
              end: 0.0,
            ).chain(CurveTween(curve: Curves.easeInCubic)),
            weight: 30,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.34),
          ),
        );

    _companySlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.14, curve: Curves.easeOutCubic),
          ),
        );

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.36, 0.50, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.36, 0.52, curve: Curves.easeOutCubic),
          ),
        );

    _pencilRise = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.52, 0.64, curve: Curves.easeOutBack),
      ),
    );

    _writeProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.64, 0.85, curve: Curves.easeInOutCubic),
      ),
    );

    _pencilExitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.85, 0.93, curve: Curves.easeOut),
      ),
    );

    _runSequence();
  }

  Future<void> _runSequence() async {
    await _controller.forward();
    if (!mounted) return;
    _goHome();
  }

  void _goHome() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => const NavigationExample(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F1117) : const Color(0xFFF8F9FB);
    final inkColor = isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);
    final mutedColor = isDark
        ? const Color(0xFF9CA3AF)
        : const Color(0xFF6B7280);
    final accentColor = isDark
        ? const Color(0xFF818CF8)
        : const Color(0xFF4F46E5);

    const noteText = 'How to be the cooler';
    // ~75% of the 44px main title, styled with a flowing italic serif/script feel
    final noteStyle = TextStyle(
      fontSize: 33,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      fontFamilyFallback: const [
        'Snell Roundhand',
        'Brush Script MT',
        'Georgia',
        'serif',
      ],
      letterSpacing: -0.3,
      height: 1.15,
      color: inkColor,
    );

    final textPainter = TextPainter(
      text: TextSpan(text: noteText, style: noteStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final double noteWidth = textPainter.width;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _goHome,
      child: Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // STAGE 1: Company Brand Mark
              FadeTransition(
                opacity: _companyOpacity,
                child: SlideTransition(
                  position: _companySlide,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/KiwiDrivers.png',
                        width: 132,
                        height: 132,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'DRIVING KIWIS',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: mutedColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // STAGE 2 & 3: "Older Brother" + Emerging Pencil + Revealed Handwriting
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final rise = _pencilRise.value;
                  final write = _writeProgress.value;
                  final exitOpacity = _pencilExitOpacity.value;

                  // Pencil starts tucked behind "Older Brother" (y = +24)
                  // and rises up to the baseline above it (y = -32)
                  final double startX = -noteWidth / 2;
                  final double pencilX = startX + (noteWidth * write);
                  final double bobY = write > 0 && write < 1
                      ? math.sin(write * math.pi * 12) * 2.4
                      : 0.0;
                  final double pencilY =
                      24.0 -
                      (56.0 * rise) +
                      bobY -
                      ((1.0 - exitOpacity) * 10.0);
                  final double pencilOpacity =
                      rise.clamp(0.0, 1.0) * exitOpacity;

                  return SizedBox(
                    width: 360,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // 1. Clipped Handwriting ("How to be the cooler")
                        Transform.translate(
                          offset: const Offset(0, -38),
                          child: ClipPath(
                            clipper: _RevealWidthClipper(
                              progress: write.clamp(0.0, 1.0),
                            ),
                            child: Text(
                              noteText,
                              maxLines: 1,
                              softWrap: false,
                              style: noteStyle,
                            ),
                          ),
                        ),

                        // 2. Pencil behind "Older Brother" while emerging
                        if (rise < 0.45)
                          _PencilWidget(
                            x: pencilX,
                            y: pencilY,
                            opacity: pencilOpacity,
                            accentColor: accentColor,
                            inkColor: inkColor,
                          ),

                        // 3. Main Title ("Older Brother")
                        Transform.translate(
                          offset: const Offset(0, 14),
                          child: FadeTransition(
                            opacity: _titleOpacity,
                            child: SlideTransition(
                              position: _titleSlide,
                              child: Text(
                                'Older Brother',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: inkColor,
                                  fontSize: 44,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1.4,
                                  height: 1.05,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 4. Pencil in front once clear of the title
                        if (rise >= 0.45)
                          _PencilWidget(
                            x: pencilX,
                            y: pencilY,
                            opacity: pencilOpacity,
                            accentColor: accentColor,
                            inkColor: inkColor,
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RevealWidthClipper extends CustomClipper<Path> {
  final double progress;
  const _RevealWidthClipper({required this.progress});
  @override
  Path getClip(Size size) {
    final path = Path();
    if (progress <= 0.0) return path;
    // Slight diagonal slant on the right edge so it matches the angled pencil tip
    final revealX = size.width * progress;
    path.addRect(Rect.fromLTWH(-4, -8, revealX + 4, size.height + 16));
    return path;
  }

  @override
  bool shouldReclip(_RevealWidthClipper oldClipper) =>
      oldClipper.progress != progress;
}

class _PencilWidget extends StatelessWidget {
  final double x;
  final double y;
  final double opacity;
  final Color accentColor;
  final Color inkColor;
  const _PencilWidget({
    required this.x,
    required this.y,
    required this.opacity,
    required this.accentColor,
    required this.inkColor,
  });
  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.01) return const SizedBox.shrink();
    // Scaled up (~42x42) to match the larger 33px handwriting
    return Transform.translate(
      offset: Offset(x + 21, y - 21),
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: const Size(42, 42),
          painter: _PencilPainter(bodyColor: accentColor, tipColor: inkColor),
        ),
      ),
    );
  }
}

class _PencilPainter extends CustomPainter {
  final Color bodyColor;
  final Color tipColor;
  const _PencilPainter({required this.bodyColor, required this.tipColor});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(0, size.height);
    canvas.rotate(-38 * math.pi / 180);
    final bodyPaint = Paint()..color = bodyColor;
    final woodPaint = Paint()..color = const Color(0xFFF3D2A2);
    final leadPaint = Paint()..color = tipColor;
    final eraserPaint = Paint()..color = const Color(0xFFF472B6);
    final ferrulePaint = Paint()..color = const Color(0xFF9CA3AF);
    // Wood cone tip
    final conePath = Path()
      ..moveTo(0, 0)
      ..lineTo(10.5, -5.0)
      ..lineTo(10.5, 5.0)
      ..close();
    canvas.drawPath(conePath, woodPaint);
    // Graphite point
    final leadPath = Path()
      ..moveTo(0, 0)
      ..lineTo(4.5, -2.2)
      ..lineTo(4.5, 2.2)
      ..close();
    canvas.drawPath(leadPath, leadPaint);
    // Indigo pencil barrel
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10.5, -5.0, 26, 10),
        const Radius.circular(1.5),
      ),
      bodyPaint,
    );
    // Metal ferrule band
    canvas.drawRect(const Rect.fromLTWH(36.5, -5.0, 3.0, 10), ferrulePaint);
    // Eraser cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(39.5, -5.0, 5.5, 10),
        const Radius.circular(2.0),
      ),
      eraserPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PencilPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor || oldDelegate.tipColor != tipColor;
}
