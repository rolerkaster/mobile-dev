class WeatherCurrent {
  final String cityName;
  final double temperature;
  final String description;
  final String iconCode;
  final double feelsLike;
  final int pressure;
  final int humidity;
  final double windSpeed;

  WeatherCurrent({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.feelsLike,
    required this.pressure,
    required this.humidity,
    required this.windSpeed,
  });
}

class WeatherForecastItem {
  final DateTime dateTime;
  final double temperature;
  final String description;
  final String iconCode;
  final bool isNight;

  WeatherForecastItem({
    required this.dateTime,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.isNight,
  });
}
