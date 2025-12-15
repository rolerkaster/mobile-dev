import 'package:flutter/material.dart';

import 'weather_models.dart';
import 'weather_service.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // Замените на свой ключ OpenWeatherMap.
  static const String _apiKey = 'YOUR_API_KEY_HERE';

  late final WeatherService _service =
      WeatherService(apiKey: _apiKey); // ignore: unused_field

  final List<String> _cities = <String>[
    'Moscow',
    'Saint Petersburg',
    'London',
    'New York',
    'Tokyo',
  ];

  String _selectedCity = 'Moscow';

  WeatherCurrent? _current;
  List<WeatherForecastItem>? _forecast;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final current = await _service.fetchCurrentByCity(_selectedCity);
      final forecast = await _service.fetchForecastByCity(_selectedCity);

      setState(() {
        _current = current;
        _forecast = forecast;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Прогноз погоды'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedCity,
                    isExpanded: true,
                    items: _cities
                        .map(
                          (city) => DropdownMenuItem<String>(
                            value: city,
                            child: Text(city),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedCity = value;
                      });
                      _loadWeather();
                    },
                  ),
                ),
                IconButton(
                  onPressed: _loadWeather,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Обновить',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Expanded(
                child: Center(
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Expanded(
                child: CustomScrollView(
                  slivers: <Widget>[
                    if (_current != null)
                      SliverToBoxAdapter(
                        child: _CurrentWeatherCard(current: _current!),
                      ),
                    if (_forecast != null) ...<Widget>[
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 16, bottom: 8),
                          child: Text(
                            'Прогноз на ближайшие дни и ночи',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SliverList.builder(
                        itemBuilder: (context, index) {
                          final item = _forecast![index];
                          return _ForecastTile(item: item);
                        },
                        itemCount: _forecast!.length,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CurrentWeatherCard extends StatelessWidget {
  const _CurrentWeatherCard({required this.current});

  final WeatherCurrent current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final temp = current.temperature.toStringAsFixed(1);
    final feels = current.feelsLike.toStringAsFixed(1);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      current.cityName,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      current.description,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                _WeatherIcon(iconCode: current.iconCode, size: 56),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$temp°C',
              style: theme.textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: <Widget>[
                _InfoChip(
                  icon: Icons.thermostat,
                  label: 'Ощущается как $feels°C',
                ),
                _InfoChip(
                  icon: Icons.air,
                  label: 'Ветер ${current.windSpeed.toStringAsFixed(1)} м/с',
                ),
                _InfoChip(
                  icon: Icons.water_drop,
                  label: 'Влажность ${current.humidity}%',
                ),
                _InfoChip(
                  icon: Icons.speed,
                  label: 'Давление ${current.pressure} гПа',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastTile extends StatelessWidget {
  const _ForecastTile({required this.item});

  final WeatherForecastItem item;

  @override
  Widget build(BuildContext context) {
    final time =
        '${item.dateTime.day.toString().padLeft(2, '0')}.${item.dateTime.month.toString().padLeft(2, '0')} '
        '${item.dateTime.hour.toString().padLeft(2, '0')}:00';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: _WeatherIcon(iconCode: item.iconCode),
        title: Text('$time • ${item.isNight ? 'Ночь' : 'День'}'),
        subtitle: Text(item.description),
        trailing: Text('${item.temperature.toStringAsFixed(1)}°C'),
      ),
    );
  }
}

class _WeatherIcon extends StatelessWidget {
  const _WeatherIcon({required this.iconCode, this.size = 32});

  final String iconCode;
  final double size;

  @override
  Widget build(BuildContext context) {
    // OpenWeatherMap предоставляет PNG-иконки по коду.
    final url = 'https://openweathermap.org/img/wn/$iconCode@2x.png';
    return Image.network(
      url,
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.cloud, size: size),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}


