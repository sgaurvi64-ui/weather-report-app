import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'data/weather_repository.dart';
import 'screens/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/weather_api_service.dart';
import 'services/weather_storage_service.dart';

class WeatherApp extends StatelessWidget {
  const WeatherApp({
    super.key,
    this.weatherApiKey = 'd4d5c1379afad8ac4216320b05ceb603',
  });

  final String weatherApiKey;

  @override
  Widget build(BuildContext context) {
    final firebaseAuth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;

    final authService = AuthService(
      firebaseAuth: firebaseAuth,
      firestore: firestore,
    );

    final weatherRepository = WeatherRepository(
      apiService: WeatherApiService(apiKey: weatherApiKey),
      storageService: WeatherStorageService(firestore: firestore),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather Application',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      ),
      home: AuthGate(
        authService: authService,
        weatherRepository: weatherRepository,
      ),
    );
  }
}
