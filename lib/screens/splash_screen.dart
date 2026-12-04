import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../blocs/auth/auth_bloc.dart';
import '../core/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1650), () {
      if (!mounted) return;
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        context.go('/home');
      } else {
        context.go('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoonLitTheme.button,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 86,
              width: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    MoonLitTheme.primary.withValues(alpha: 0.9),
                    MoonLitTheme.bronze.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(
                Icons.light_mode_rounded,
                color: MoonLitTheme.canvas,
                size: 38,
              ),
            )
                .animate()
                .fadeIn(duration: 550.ms)
                .scale(begin: const Offset(0.82, 0.82), end: const Offset(1, 1)),
            const SizedBox(height: 20),
            const Text(
              'MOONLIT',
              style: TextStyle(
                color: MoonLitTheme.canvas,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 6,
              ),
            ).animate().fadeIn(delay: 220.ms, duration: 500.ms).slideY(begin: 0.2, end: 0),
            const SizedBox(height: 8),
            Text(
              'MODULAR ARCHITECTURAL LIGHTING',
              style: TextStyle(
                color: MoonLitTheme.canvas.withValues(alpha: 0.6),
                fontSize: 11,
                letterSpacing: 2.2,
              ),
            ).animate().fadeIn(delay: 420.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
