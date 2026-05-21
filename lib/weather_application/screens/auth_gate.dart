import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/weather_repository.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'weather_home_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.authService,
    required this.weatherRepository,
  });

  final AuthService authService;
  final WeatherRepository weatherRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginPage(authService: authService);
        }

        return WeatherHomePage(
          authService: authService,
          repository: weatherRepository,
          user: user,
        );
      },
    );
  }
}
