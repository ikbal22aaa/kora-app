import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'services/auth_service.dart';
import 'screens/landing_screen.dart';
import 'screens/dashboard_screen.dart';

class KoraJobApp extends StatelessWidget {
  const KoraJobApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KoraJob',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    switch (auth.status) {
      case AuthStatus.uninitialized:
      case AuthStatus.loading:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case AuthStatus.authenticated:
        return const DashboardScreen();
      case AuthStatus.unauthenticated:
        return const LandingScreen();
    }
  }
}
