class WeatherForecast {
  const WeatherForecast({
    required this.city,
    required this.dateLabel,
    required this.temperatureCelsius,
    required this.condition,
    required this.highCelsius,
    required this.lowCelsius,
    required this.humidity,
    required this.windSpeedKph,
    required this.visibilityKm,
    required this.uvIndex,
    required this.hourly,
    required this.weekly,
  });

  final String city;
  final String dateLabel;
  final int temperatureCelsius;
  final String condition;
  final int highCelsius;
  final int lowCelsius;
  final int humidity;
  final int windSpeedKph;
  final int visibilityKm;
  final int uvIndex;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> weekly;
}

class HourlyForecast {
  const HourlyForecast({
    required this.timeLabel,
    required this.temperatureCelsius,
    required this.iconName,
  });

  final String timeLabel;
  final int temperatureCelsius;
  final String iconName;
}

class DailyForecast {
  const DailyForecast({
    required this.dayLabel,
    required this.condition,
    required this.highCelsius,
    required this.lowCelsius,
  });

  final String dayLabel;
  final String condition;
  final int highCelsius;
  final int lowCelsius;
}
