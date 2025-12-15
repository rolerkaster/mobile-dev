import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_models.dart';

/// Сервис работы с OpenWeatherMap API.
class WeatherService {
  WeatherService({required this.apiKey});

  /// Ваш API-ключ OpenWeatherMap.
  ///
  /// Получить можно бесплатно после регистрации:
  /// https://home.openweathermap.org/api_keys
  final String apiKey;

  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<WeatherCurrent> fetchCurrentByCity(String cityName) async {
    final uri = Uri.parse(
      '$_baseUrl/weather?q=$cityName&appid=$apiKey&units=metric&lang=ru',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Ошибка загрузки текущей погоды (${response.statusCode})',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return WeatherCurrent(
      cityName: data['name'] as String,
      temperature: (data['main']['temp'] as num).toDouble(),
      feelsLike: (data['main']['feels_like'] as num).toDouble(),
      pressure: (data['main']['pressure'] as num).toInt(),
      humidity: (data['main']['humidity'] as num).toInt(),
      windSpeed: (data['wind']['speed'] as num).toDouble(),
      description: (data['weather'][0]['description'] as String),
      iconCode: (data['weather'][0]['icon'] as String),
    );
  }

  /// Прогноз на 5 дней с шагом 3 часа.
  Future<List<WeatherForecastItem>> fetchForecastByCity(String cityName) async {
    final uri = Uri.parse(
      '$_baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric&lang=ru',
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Ошибка загрузки прогноза (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (data['list'] as List<dynamic>).cast<Map<String, dynamic>>();

    return list
        .map(
          (item) => WeatherForecastItem(
            dateTime: DateTime.parse(item['dt_txt'] as String),
            temperature: (item['main']['temp'] as num).toDouble(),
            description: (item['weather'][0]['description'] as String),
            iconCode: (item['weather'][0]['icon'] as String),
            isNight: (item['weather'][0]['icon'] as String).contains('n'),
          ),
        )
        .toList();
  }
}
