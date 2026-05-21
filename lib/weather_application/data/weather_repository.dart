import '../models/weather_forecast.dart';
import '../services/weather_api_service.dart';
import '../services/weather_storage_service.dart';

class WeatherRepository {
  WeatherRepository({
    required this.apiService,
    required this.storageService,
  });

  final WeatherApiService apiService;
  final WeatherStorageService storageService;

  Future<WeatherForecast> getForecast({
    String? city,
    String? userId,
  }) async {
    final savedCity = userId == null ? null : await storageService.getLastCity(userId);
    final targetCity = (city == null || city.trim().isEmpty) ? (savedCity ?? 'Mumbai') : city.trim();

    final forecast = await apiService.fetchForecast(targetCity);

    if (userId != null) {
      await storageService.saveLastCity(
        userId: userId,
        city: forecast.city,
      );
    }

    return forecast;
  }
}
