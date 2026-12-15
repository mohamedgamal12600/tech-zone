import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/state/auth_model.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../onboarding/splash_screen.dart';
import 'login_screen.dart';

/// Shows the splash animation for a minimum duration, then decides between
/// [HomeScreen] (signed in), [OnboardingScreen] (first launch) and
/// [LoginScreen].
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _minSplashPassed = false;
  bool _hasSeenOnboarding = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) {
        setState(() => _minSplashPassed = true);
      }
    });
  }

  Future<void> _checkOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool('onboarding_seen') ?? false;
      if (mounted) setState(() => _hasSeenOnboarding = seen);
    } catch (_) {
      if (mounted) setState(() => _hasSeenOnboarding = true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authModel = context.watch<AuthModel>();

    return StreamBuilder<AppUser?>(
      stream: authModel.authStateChanges,
      initialData: authModel.currentUser,
      builder: (context, snapshot) {
        if (!_minSplashPassed) return const SplashScreen();

        if (snapshot.data != null) return const HomeScreen();
        if (!_hasSeenOnboarding) return const OnboardingScreen();
        return const LoginScreen();
      },
    );
  }
}
