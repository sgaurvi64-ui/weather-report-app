import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_forecast.dart';

class WeatherApiService {
  WeatherApiService({
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  Future<WeatherForecast> fetchForecast(String city) async {
    if (apiKey == 'ADD_OPENWEATHER_API_KEY_HERE' || apiKey.trim().isEmpty) {
      throw Exception('Add your OpenWeather API key in WeatherApp before running this module.');
    }

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
      'q': city,
      'appid': apiKey,
      'units': 'metric',
    });

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Weather API failed with status ${response.statusCode}.');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (json['list'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    if (items.isEmpty) {
      throw Exception('No forecast data found for $city.');
    }

    final cityData = json['city'] as Map<String, dynamic>? ?? const {};
    final current = items.first;
    final currentMain = current['main'] as Map<String, dynamic>? ?? const {};
    final currentWeather = _firstMap(current['weather']);

    return WeatherForecast(
      city: (cityData['name'] as String?) ?? city,
      dateLabel: _formatDateLabel((current['dt_txt'] as String?) ?? ''),
      temperatureCelsius: _toInt(currentMain['temp']),
      condition: (currentWeather['main'] as String?) ?? 'Clear',
      highCelsius: _toInt(currentMain['temp_max']),
      lowCelsius: _toInt(currentMain['temp_min']),
      humidity: _toInt(currentMain['humidity']),
      windSpeedKph: (_toDouble((current['wind'] as Map<String, dynamic>? ?? const {})['speed']) * 3.6).round(),
      visibilityKm: (_toDouble(current['visibility']) / 1000).round(),
      uvIndex: 0,
      hourly: items.take(5).map(_mapHourly).toList(),
      weekly: _buildDailyForecast(items),
    );
  }

  HourlyForecast _mapHourly(Map<String, dynamic> item) {
    final main = item['main'] as Map<String, dynamic>? ?? const {};
    final weather = _firstMap(item['weather']);

    return HourlyForecast(
      timeLabel: _formatTimeLabel((item['dt_txt'] as String?) ?? ''),
      temperatureCelsius: _toInt(main['temp']),
      iconName: _mapIconName((weather['main'] as String?) ?? ''),
    );
  }

  List<DailyForecast> _buildDailyForecast(List<Map<String, dynamic>> items) {
    final grouped = <String, List<Map<String, dynamic>>>{};

    for (final item in items) {
      final dtTxt = (item['dt_txt'] as String?) ?? '';
      final key = dtTxt.split(' ').first;
      grouped.putIfAbsent(key, () => <Map<String, dynamic>>[]).add(item);
    }

    return grouped.entries.take(5).map((entry) {
      final entries = entry.value;
      var high = -1000.0;
      var low = 1000.0;
      var label = 'Clear';

      for (final item in entries) {
        final main = item['main'] as Map<String, dynamic>? ?? const {};
        final maxTemp = _toDouble(main['temp_max']);
        final minTemp = _toDouble(main['temp_min']);
        if (maxTemp > high) {
          high = maxTemp;
        }
        if (minTemp < low) {
          low = minTemp;
        }

        final weather = _firstMap(item['weather']);
        label = (weather['main'] as String?) ?? label;
      }

      return DailyForecast(
        dayLabel: _formatDayLabel(entry.key),
        condition: label,
        highCelsius: high.round(),
        lowCelsius: low.round(),
      );
    }).toList();
  }

  Map<String, dynamic> _firstMap(Object? value) {
    if (value is List && value.isNotEmpty && value.first is Map<String, dynamic>) {
      return value.first as Map<String, dynamic>;
    }
    return const {};
  }

  String _formatDateLabel(String value) {
    if (value.isEmpty) {
      return 'Today';
    }

    final date = DateTime.tryParse(value);
    if (date == null) {
      return value;
    }

    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }

  String _formatTimeLabel(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) {
      return value;
    }

    final hour = date.hour;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final normalizedHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '${normalizedHour.toString().padLeft(2, '0')} $suffix';
  }

  String _formatDayLabel(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) {
      return value;
    }

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  String _mapIconName(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return 'sunny';
      case 'clouds':
        return 'partly_cloudy';
      case 'rain':
      case 'drizzle':
      case 'thunderstorm':
        return 'rainy';
      case 'mist':
      case 'haze':
      case 'smoke':
        return 'windy';
      default:
        return 'partly_cloudy';
    }
  }

  int _toInt(Object? value) {
    return _toDouble(value).round();
  }

  double _toDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return 0;
  }
}
