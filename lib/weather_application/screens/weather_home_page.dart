import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/weather_repository.dart';
import '../models/weather_forecast.dart';
import '../services/auth_service.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/weather_detail_tile.dart';
import '../widgets/weather_summary_card.dart';

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({
    super.key,
    required this.authService,
    required this.repository,
    required this.user,
  });

  final AuthService authService;
  final WeatherRepository repository;
  final User user;

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final _cityController = TextEditingController();

  Future<WeatherForecast>? _forecastFuture;

  @override
  void initState() {
    super.initState();
    _loadForecast();
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _loadForecast([String? city]) {
    setState(() {
      _forecastFuture = widget.repository.getForecast(
        city: city,
        userId: widget.user.uid,
      );
    });
  }

  Future<void> _signOut() async {
    await widget.authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.user.displayName?.trim();

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<WeatherForecast>(
          future: _forecastFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _ErrorState(
                message: snapshot.error.toString(),
                onRetry: () => _loadForecast(_cityController.text),
              );
            }

            final forecast = snapshot.data;
            if (forecast == null) {
              return _ErrorState(
                message: 'No weather data available.',
                onRetry: () => _loadForecast(_cityController.text),
              );
            }

            if (_cityController.text.trim().isEmpty) {
              _cityController.text = forecast.city;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName == null || displayName.isEmpty
                                  ? 'Weather Dashboard'
                                  : 'Hello, $displayName',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.user.email ?? '',
                              style: TextStyle(color: Colors.blueGrey.shade700),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout),
                        tooltip: 'Logout',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueGrey.withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _cityController,
                            decoration: const InputDecoration(
                              hintText: 'Search city',
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.search),
                            ),
                            onSubmitted: _loadForecast,
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _loadForecast(_cityController.text),
                          child: const Text('Search'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  WeatherSummaryCard(forecast: forecast),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Hourly Forecast',
                    child: HourlyForecastList(hourly: forecast.hourly),
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Weather Details',
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.45,
                      children: [
                        WeatherDetailTile(
                          label: 'Humidity',
                          value: '${forecast.humidity}%',
                          icon: Icons.water_drop_outlined,
                        ),
                        WeatherDetailTile(
                          label: 'Wind',
                          value: '${forecast.windSpeedKph} km/h',
                          icon: Icons.air,
                        ),
                        WeatherDetailTile(
                          label: 'Visibility',
                          value: '${forecast.visibilityKm} km',
                          icon: Icons.visibility_outlined,
                        ),
                        WeatherDetailTile(
                          label: 'UV Index',
                          value: forecast.uvIndex.toString(),
                          icon: Icons.wb_sunny_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionCard(
                    title: 'Next 5 Days',
                    child: Column(
                      children: forecast.weekly
                          .map(
                            (daily) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 48,
                                    child: Text(
                                      daily.dayLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      daily.condition,
                                      style: TextStyle(
                                        color: Colors.blueGrey.shade700,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${daily.highCelsius}\u00B0 / ${daily.lowCelsius}\u00B0',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
