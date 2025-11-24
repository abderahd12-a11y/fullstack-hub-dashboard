import 'package:flutter/material.dart';

import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.service});

  final WeatherService service;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _cityController = TextEditingController(text: 'Paris');
  WeatherForecast? _forecast;
  String? _error;
  bool _isLoading = false;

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

  Future<void> _loadForecast() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      setState(() {
        _error = 'Entre le nom d’une ville.';
        _forecast = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await widget.service.fetchForecast(city);
      setState(() {
        _forecast = data;
      });
    } catch (err) {
      setState(() {
        _error = err.toString();
        _forecast = null;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    hintText: 'Paris, Alger, Montréal…',
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _loadForecast(),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _isLoading ? null : _loadForecast,
                icon: const Icon(Icons.search),
                label: const Text('Mettre à jour'),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: _isLoading
                ? const CircularProgressIndicator()
                : _error != null
                    ? Text(
                        _error!,
                        style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.error),
                        textAlign: TextAlign.center,
                      )
                    : _forecast == null
                        ? const Text('Pas encore de météo.')
                        : _ForecastDetails(forecast: _forecast!),
          ),
        ),
      ],
    );
  }
}

class _ForecastDetails extends StatelessWidget {
  const _ForecastDetails({required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              forecast.city,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              '${forecast.temperature.toStringAsFixed(1)}°C',
              style: theme.textTheme.displayMedium?.copyWith(color: theme.colorScheme.primary),
            ),
            Text(
              'Ressenti ${forecast.feelsLike.toStringAsFixed(1)}°C',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _InfoChip(icon: Icons.thermostat, label: 'Min', value: '${forecast.minTemp.toStringAsFixed(1)}°C'),
                _InfoChip(icon: Icons.thermostat_auto, label: 'Max', value: '${forecast.maxTemp.toStringAsFixed(1)}°C'),
                _InfoChip(icon: Icons.water_drop, label: 'Humidité', value: '${forecast.humidity.toStringAsFixed(0)}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text('$label: $value'),
    );
  }
}

