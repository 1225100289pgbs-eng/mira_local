import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'auth/login_screen.dart';
import 'auth/role_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final state = context.read<AppState>();
    final results = await Future.wait<Object?>([
      state.restoreSession(),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);
    final hasSession = results.first == true;
    if (hasSession) await state.waitForBusinesses();
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
    if (hasSession && state.currentOwner != null) {
      nav.push(routeForUser(state));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mira Local',
                style: AppTheme.titulo(40, color: AppColors.terracota)),
            const SizedBox(height: 8),
            const Text('Descubre. Conoce. Elige.',
                style: TextStyle(color: AppColors.gris, fontSize: 16)),
            const SizedBox(height: 32),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.terracota),
            ),
          ],
        ),
      ),
    );
  }
}