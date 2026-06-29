import 'package:flutter/material.dart';
import 'package:pferdefluester_app/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _throwController;
  late AnimationController _bounceController;

  late Animation<double> _positionY;
  late Animation<double> _rotation;
  late Animation<double> _bounce;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    // Katze reinwerfen
    _throwController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Bounce nach Landung
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _positionY = Tween<double>(begin: -400, end: 0).animate(
      CurvedAnimation(parent: _throwController, curve: Curves.easeIn),
    );

    _rotation = Tween<double>(begin: -0.5, end: 0.1).animate(
      CurvedAnimation(parent: _throwController, curve: Curves.easeIn),
    );

    _bounce =
        TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -40.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -40.0, end: 0.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -20.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -20.0, end: 0.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
        );

    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _bounceController,
        curve: const Interval(0.7, 1.0),
      ),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await _throwController.forward();
    await _bounceController.forward();
    // Icon kurz stehen lassen
    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/auth');
    }
  }

  @override
  void dispose() {
    _throwController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryLight,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_throwController, _bounceController]),
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeOut,
              child: Transform.translate(
                offset: Offset(0, _positionY.value + _bounce.value),
                child: Transform.rotate(
                  angle: _rotation.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/app_icon.png',
                        width: 150,
                        height: 150,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pferdegeflüster',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const Text(
                        'Für Pferdeflüsterer',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
