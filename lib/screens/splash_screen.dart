import 'package:flutter/material.dart';
import '../core/locator.dart';
import '../theme/app_theme.dart';
import '../widgets/cosmic_background.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

/// Animated launch screen: the Ankshastry logo rises out of the cosmic sky on a
/// glowing plate, the tagline fades in, then the app cross-fades to the
/// dashboard. Pure Flutter — no plugins.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late final Animation<double> _markScale = Tween<double>(begin: 0.72, end: 1.0)
      .animate(CurvedAnimation(
          parent: _c, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)));
  late final Animation<double> _markFade = CurvedAnimation(
      parent: _c, curve: const Interval(0.0, 0.35, curve: Curves.easeOut));
  late final Animation<double> _textFade = CurvedAnimation(
      parent: _c, curve: const Interval(0.4, 0.65, curve: Curves.easeOut));
  late final Animation<double> _textSlide = Tween<double>(begin: 14, end: 0)
      .animate(CurvedAnimation(
          parent: _c, curve: const Interval(0.4, 0.7, curve: Curves.easeOutCubic)));
  late final Animation<double> _outFade = Tween<double>(begin: 1, end: 0)
      .animate(CurvedAnimation(
          parent: _c, curve: const Interval(0.9, 1.0, curve: Curves.easeIn)));

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        final authed = Locator.tokenStorage.isAuthenticated;
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (context, a, b) => authed
                ? const DashboardScreen()
                : const LoginScreen(),
            transitionsBuilder: (context, anim, sec, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    });
    // Start only after the first frame is on screen, so the animation always
    // plays from the beginning even when engine warm-up delays that frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        brightness: Brightness.light,
        starCount: 120,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              return Opacity(
                opacity: _outFade.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _markFade,
                      child: ScaleTransition(
                        scale: _markScale,
                        child: const _LogoPlate(),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Opacity(
                      opacity: _textFade.value,
                      child: Transform.translate(
                        offset: Offset(0, _textSlide.value),
                        child: const Text(
                          'NUMEROLOGY · ASTROLOGY',
                          style: TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 42),
                    Opacity(
                      opacity: _textFade.value,
                      child: SizedBox(
                        width: 96,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            minHeight: 2.5,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.16),
                            valueColor: const AlwaysStoppedAnimation(
                                AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LogoPlate extends StatelessWidget {
  const _LogoPlate();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 54,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Image.asset(
        'assets/logo/Ankur_Logo.png',
        width: 210,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
