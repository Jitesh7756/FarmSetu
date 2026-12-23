
import 'package:material_ui/material_ui.dart';

import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  final String village;
  final String district;

  const WeatherScreen({
    super.key,
    required this.village,
    required this.district,
  });

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  void _loadWeather() {
    _weatherFuture = WeatherService.getWeather(
      village: widget.village,
      district: widget.district,
    );
  }

  Future<void> _refreshWeather() async {
    setState(_loadWeather);
    await _weatherFuture;
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'Unknown date';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]}';
  }

  IconData _weatherIcon(dynamic code) {
    final value = code is num ? code.toInt() : -1;

    if (value == 0) return Icons.wb_sunny;
    if (value <= 3) return Icons.cloud;
    if (value == 45 || value == 48) return Icons.foggy;
    if (value >= 51 && value <= 67) return Icons.grain;
    if (value >= 71 && value <= 86) return Icons.ac_unit;
    if (value >= 95) return Icons.thunderstorm;

    return Icons.cloud_queue;
  }

  Widget _weatherMetric({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 27),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeather(Map<String, dynamic> data) {
    final current = Map<String, dynamic>.from(data['current']);
    final daily = Map<String, dynamic>.from(data['daily']);

    final temperature = current['temperature_2m'] ?? '--';
    final feelsLike = current['apparent_temperature'] ?? '--';
    final humidity = current['relative_humidity_2m'] ?? '--';
    final wind = current['wind_speed_10m'] ?? '--';
    final rainfall = current['precipitation'] ?? '--';
    final weatherCode = current['weather_code'];

    final dates = daily['time'] as List? ?? [];
    final codes = daily['weather_code'] as List? ?? [];
    final maximums = daily['temperature_2m_max'] as List? ?? [];
    final minimums = daily['temperature_2m_min'] as List? ?? [];
    final rainProbabilities =
        daily['precipitation_probability_max'] as List? ?? [];
    final rainAmounts = daily['precipitation_sum'] as List? ?? [];

    final description =
        WeatherService.weatherDescription(weatherCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1565C0),
                Color(0xFF42A5F5),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 23,
              ),
              const SizedBox(height: 5),
              Text(
                '${data['location']}, ${data['district']}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Icon(
                _weatherIcon(weatherCode),
                color: Colors.white,
                size: 65,
              ),
              const SizedBox(height: 8),
              Text(
                '$temperature °C',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Feels like $feelsLike °C',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Current Weather Details',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.8,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          children: [
            _weatherMetric(
              icon: Icons.water_drop,
              title: 'Humidity',
              value: '$humidity%',
            ),
            _weatherMetric(
              icon: Icons.air,
              title: 'Wind speed',
              value: '$wind km/h',
            ),
            _weatherMetric(
              icon: Icons.grain,
              title: 'Current rainfall',
              value: '$rainfall mm',
            ),
            _weatherMetric(
              icon: Icons.thermostat,
              title: 'Feels like',
              value: '$feelsLike °C',
            ),
          ],
        ),

        const SizedBox(height: 20),

        const Text(
          'Five-Day Weather Forecast',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        ...List.generate(dates.length, (index) {
          final code = index < codes.length ? codes[index] : null;
          final max = index < maximums.length ? maximums[index] : '--';
          final min = index < minimums.length ? minimums[index] : '--';
          final rainProbability = index < rainProbabilities.length
              ? rainProbabilities[index]
              : '--';
          final rainAmount = index < rainAmounts.length
              ? rainAmounts[index]
              : '--';

          return Card(
            margin: const EdgeInsets.only(bottom: 9),
            child: ListTile(
              leading: Icon(
                _weatherIcon(code),
                color: Colors.blue,
                size: 30,
              ),
              title: Text(
                _formatDate(dates[index]),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${WeatherService.weatherDescription(code)}\n'
                'Rain chance: $rainProbability%  •  Rain: $rainAmount mm',
              ),
              isThreeLine: true,
              trailing: Text(
                '$max° / $min°',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        Card(
          color: Colors.green.withValues(alpha: 0.08),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.agriculture, color: Colors.green),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Weather-based Farming Precautions',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  '• Check the forecast before planning irrigation.\n'
                  '• Avoid spraying during strong winds or rainfall.\n'
                  '• Ensure proper field drainage during heavy rain.\n'
                  '• Monitor crops during unusually hot or humid conditions.\n'
                  '• Use local agricultural advisories before making '
                  'important farm decisions.',
                  style: TextStyle(height: 1.6),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Weather information is provided by Open-Meteo. '
          'Forecasts are estimates and may differ from actual local '
          'conditions. This information is for general farm planning '
          'and is not a substitute for official weather warnings.',
          style: TextStyle(fontSize: 12, height: 1.5),
        ),

        const SizedBox(height: 6),

        const Text(
          'Weather data: Open-Meteo',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh weather',
            onPressed: _refreshWeather,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _weatherFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 14),
                    Text('Loading local weather...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 60,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Weather information unavailable',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        snapshot.error.toString()
                            .replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _refreshWeather,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Check your internet connection and verify '
                        'your village and district in your profile.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text('No weather information available.'),
              );
            }

            return RefreshIndicator(
              onRefresh: _refreshWeather,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: _buildWeather(snapshot.data!),
              ),
            );
          },
        ),
      ),
    );
  }
}
