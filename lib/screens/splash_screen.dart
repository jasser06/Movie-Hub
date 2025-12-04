// splash_screen.dart
// First screen shown when app launches
// Displays app logo with animations
// Checks authentication status and navigates accordingly

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/auth_provider.dart';
import '../utils/routes.dart';

/// SplashScreen
/// Initial screen displayed on app launch
///
/// Features:
/// - Animated logo/title with AnimatedOpacity
/// - Checks user authentication status
/// - Auto-navigates to home (if logged in) or login screen (if not)
/// - Uses Lottie animation for visual appeal
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _pulseController;
  late AnimationController _particlesController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    // Main animation controller
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Pulse animation for glow effect
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    // Particles animation
    _particlesController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _rotateAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _particlesController,
        curve: Curves.linear,
      ),
    );

    _controller.forward();
    _navigateAfterDelay();
  }

  /// Checks authentication status and navigates to appropriate screen
  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.isAuthenticated) {
      AppRoutes.navigateAndRemoveUntil(context, AppRoutes.home);
    } else {
      AppRoutes.navigateAndRemoveUntil(context, AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [
              Color(0xFF1a1a1a),
              Color(0xFF0A0A0A),
              Colors.black,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated particles background
            ...List.generate(20, (index) {
              final angle = (index * 18.0) * (3.14159 / 180);
              final distance = 100.0 + (index % 3) * 50.0;
              return AnimatedBuilder(
                animation: _rotateAnimation,
                builder: (context, child) {
                  final rotation = _rotateAnimation.value * 2 * 3.14159;
                  final x = distance *
                      (index % 2 == 0 ? 1 : -1) *
                      (index % 3 == 0 ? 0.5 : 1);
                  final y = distance *
                      (index % 2 == 0 ? -1 : 1) *
                      (index % 3 == 1 ? 0.7 : 1);

                  return Positioned(
                    left: MediaQuery.of(context).size.width / 2 +
                        x * (0.5 + 0.5 * (rotation % 3.14159)),
                    top: MediaQuery.of(context).size.height / 2 +
                        y * (0.5 + 0.5 * ((rotation + angle) % 3.14159)),
                    child: Opacity(
                      opacity: 0.3 * (0.5 + 0.5 * ((rotation + angle) % 1)),
                      child: Container(
                        width: 3 + (index % 3) * 2,
                        height: 3 + (index % 3) * 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              index % 2 == 0
                                  ? const Color(0xFFE50914)
                                  : const Color(0xFFFFD700),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            // Main content
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Cinematic logo with animated glow effect
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Color(0xFFE50914)
                                      .withOpacity(0.3 * _pulseAnimation.value),
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFE50914)
                                      .withOpacity(0.5 * _pulseAnimation.value),
                                  blurRadius: 60 * _pulseAnimation.value,
                                  spreadRadius: 10 * _pulseAnimation.value,
                                ),
                              ],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF1a1a1a),
                                border: Border.all(
                                  color: const Color(0xFFE50914),
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFFFFD700).withOpacity(
                                        0.2 * _pulseAnimation.value),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: RotationTransition(
                                turns: Tween<double>(begin: 0.0, end: 0.05)
                                    .animate(
                                  CurvedAnimation(
                                    parent: _pulseController,
                                    curve: Curves.easeInOut,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.movie_filter_rounded,
                                  size: 80,
                                  color: Color(0xFFE50914),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 40),

                      // App title with elegant styling
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFFE50914),
                            Color(0xFFFFD700),
                            Color(0xFFE50914),
                          ],
                        ).createShader(bounds),
                        child: const Text(
                          'MovieHub',
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 4,
                            shadows: [
                              Shadow(
                                color: Colors.black,
                                offset: Offset(0, 4),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Elegant subtitle
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              const Color(0xFFE50914).withOpacity(0.1),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Text(
                          'Your Cinematic Universe',
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFFB3B3B3),
                            letterSpacing: 3,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),

                      const SizedBox(height: 60),

                      // Modern loading indicator
                      const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFE50914),
                          ),
                          backgroundColor: Color(0xFF1a1a1a),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom branding
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFE50914),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Powered by TMDB',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFE50914),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
