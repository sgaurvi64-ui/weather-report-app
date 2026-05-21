import 'package:flutter/material.dart';

import '../models/weather_forecast.dart';

class HourlyForecastList extends StatelessWidget {
  const HourlyForecastList({
    super.key,
    required this.hourly,
  });

  final List<HourlyForecast> hourly;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: hourly
            .map(
              (item) => Container(
                width: 82,
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      item.timeLabel,
                      style: TextStyle(
                        color: Colors.blueGrey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Icon(
                      _iconFor(item.iconName),
                      color: const Color(0xFF0D47A1),
                      size: 24,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.temperatureCelsius}\u00B0',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  IconData _iconFor(String iconName) {
    switch (iconName) {
      case 'sunny':
        return Icons.wb_sunny_outlined;
      case 'partly_cloudy':
        return Icons.wb_cloudy_outlined;
      case 'windy':
        return Icons.air;
      case 'rainy':
        return Icons.grain;
      case 'night':
        return Icons.nightlight_outlined;
      default:
        return Icons.cloud_outlined;
    }
  }
}
