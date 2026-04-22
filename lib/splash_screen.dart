import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainCtrl;
  late AnimationController _pulseCtrl;

  final String _word = 'طلباتك';

  @override
  void initState() {
    super.initState();
    _mainCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

    Future.delayed(const Duration(milliseconds: 3600), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letters = _word.split('');
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B0B0B), Color(0xFF1A0E08)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _mainCtrl,
              builder: (context, _) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    Builder(builder: (context) {
                      final t = Curves.easeOut.transform(_interval(_mainCtrl.value, 0.1, 0.6));
                      final y = (1 - t) * 40;
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, y),
                          child: Text(
                            _word,
                            style: GoogleFonts.cairo(
                              fontSize: _responsiveSize(context, 58, 104),
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFF8F6F3),
                              letterSpacing: 0.5,
                              height: 1,
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    // Underline
                    LayoutBuilder(
                      builder: (context, box) {
                        final width = math.min(520.0, box.maxWidth * 0.82);
                        final t = Curves.easeOut.transform(_interval(_mainCtrl.value, 0.6, 0.95));
                        return Container(
                          height: 1,
                          width: width * t,
                          color: const Color(0xFFF8F6F3).withOpacity(0.18),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    // Subtitle
                    Opacity(
                      opacity: _interval(_mainCtrl.value, 0.7, 1.0),
                      child: Text(
                        'طلباتك ابيس',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: _responsiveSize(context, 12, 16),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: const Color(0xFFF8F6F3).withOpacity(0.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Badge
                    Opacity(
                      opacity: _interval(_mainCtrl.value, 0.78, 1.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFF8F6F3).withOpacity(0.1)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _pulseCtrl,
                              builder: (context, _) {
                                final pulse = 0.7 + (math.sin(_pulseCtrl.value * math.pi * 2) + 1) * 0.15;
                                return Opacity(
                                  opacity: pulse,
                                  child: Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'خدمة ابيس توصيل ',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                                color: const Color(0xFFF8F6F3).withOpacity(0.45),
                              ),
                            ),
                            Text(
                              'خلال 30 دقيقة',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                                color: AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  double _interval(double t, double start, double end) {
    if (t <= start) return 0;
    if (t >= end) return 1;
    return (t - start) / (end - start);
  }

  double _responsiveSize(BuildContext context, double min, double max) {
    final w = MediaQuery.of(context).size.width;
    final clamped = w * 0.22;
    return clamped.clamp(min, max);
  }
}
