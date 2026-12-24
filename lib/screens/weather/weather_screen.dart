
import 'package:flutter/material.dart';
import '../../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  static const Color backgroundColor = Color(0xFFF5F7F4);
  static const Color primaryColor = Color(0xFF006341);
  static const Color mossColor = Color(0xFF2E6B4E);
  static const Color textColor = Color(0xFF252B26);
  static const Color secondaryTextColor = Color(0xFF718078);

  final WeatherService _weatherService = WeatherService();

  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _weatherFuture = _weatherService.getWeather();
  }

  void _refreshWeather() {
    setState(() {
      _weatherFuture = _weatherService.getWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SMART IRRIGATION',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF252B26),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Cuaca',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Informasi cuaca untuk lokasi kamu',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 24),

              FutureBuilder<Map<String, dynamic>>(
                future: _weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return _buildLoading();
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return _buildError(
                      snapshot.error?.toString(),
                    );
                  }

                  final data = snapshot.data!;
                  final current = data['current'];
                  final daily = data['daily'];

                  final temperature =
                      (current['temperature_2m'] as num).toDouble();

                  final humidity =
                      (current['relative_humidity_2m'] as num).toInt();

                  final weatherCode =
                      (current['weather_code'] as num).toInt();

                  final rainProbability =
                      ((daily['precipitation_probability_max'] as List)
                              .first as num)
                          .toInt();

                  final description =
                      WeatherService.getWeatherDescription(weatherCode);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWeatherCard(
                        temperature: temperature,
                        description: description,
                        weatherCode: weatherCode,
                        humidity: humidity,
                        rainProbability: rainProbability,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Prakiraan Hari Ini',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      _buildForecastCard(data),

                      const SizedBox(height: 20),

                      const Text(
                        'Pengaruh terhadap Irigasi',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      _buildIrrigationInfo(rainProbability),

                      const SizedBox(height: 16),

                      Center(
                        child: Text(
                          'Data diperbarui: ${current['time']}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: secondaryTextColor,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton.icon(
                          onPressed: _refreshWeather,
                          icon: const Icon(
                            Icons.refresh,
                            size: 18,
                          ),
                          label: const Text('Perbarui Cuaca'),
                          style: TextButton.styleFrom(
                            foregroundColor: primaryColor,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan loading
  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(
              color: primaryColor,
            ),
            SizedBox(height: 16),
            Text(
              'Mengambil lokasi dan data cuaca...',
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan jika terjadi error
  Widget _buildError(String? error) {
    String message =
        'Periksa koneksi internet dan pengaturan lokasi HP kamu.';

    if (error != null) {
      if (error.contains('GPS belum aktif')) {
        message = 'GPS HP belum aktif. Silakan aktifkan lokasi terlebih dahulu.';
      } else if (error.contains('Izin lokasi')) {
        message = 'Aplikasi membutuhkan izin lokasi untuk menampilkan cuaca.';
      } else if (error.contains('permanen')) {
        message =
            'Izin lokasi ditolak permanen. Aktifkan melalui pengaturan aplikasi.';
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.location_off_outlined,
            size: 48,
            color: secondaryTextColor,
          ),
          const SizedBox(height: 12),
          const Text(
            'Data cuaca tidak dapat dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _refreshWeather,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu cuaca utama
  Widget _buildWeatherCard({
    required double temperature,
    required String description,
    required int weatherCode,
    required int humidity,
    required int rainProbability,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Colors.white70,
              ),
              SizedBox(width: 6),
              Text(
                'Lokasi ESP 32-S3 saat ini',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${temperature.toStringAsFixed(1)}°C',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Icon(
                _weatherIcon(weatherCode),
                size: 76,
                color: const Color(0xFFDCE9DF),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.water_drop_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Kelembapan udara',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '$humidity%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.umbrella_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Peluang hujan hari ini',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      '$rainProbability%',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Prakiraan cuaca per waktu
  Widget _buildForecastCard(Map<String, dynamic> data) {
    final hourly = data['hourly'];
    final times = hourly['time'] as List;
    final temperatures = hourly['temperature_2m'] as List;
    final weatherCodes = hourly['weather_code'] as List;
    final rainProbabilities =
        hourly['precipitation_probability'] as List;

    final targetHours = [
      {'time': 'Pagi', 'hour': 6},
      {'time': 'Siang', 'hour': 12},
      {'time': 'Sore', 'hour': 15},
      {'time': 'Malam', 'hour': 21},
    ];

    final forecast = targetHours.map((target) {
      final targetHour = target['hour'] as int;

      int selectedIndex = 0;
      int smallestDifference = 24;

      for (int i = 0; i < times.length; i++) {
        final hour = DateTime.parse(times[i]).hour;
        final difference = (hour - targetHour).abs();

        if (difference < smallestDifference) {
          smallestDifference = difference;
          selectedIndex = i;
        }
      }

      return {
        'time': target['time'] as String,
        'temperature':
            (temperatures[selectedIndex] as num).toDouble(),
        'code': (weatherCodes[selectedIndex] as num).toInt(),
        'rain': (rainProbabilities[selectedIndex] as num).toInt(),
      };
    }).toList();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: forecast.map((item) {
          return Expanded(
            child: Column(
              children: [
                Text(
                  item['time'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                  ),
                ),
                const SizedBox(height: 12),
                Icon(
                  _weatherIcon(item['code'] as int),
                  size: 26,
                  color: mossColor,
                ),
                const SizedBox(height: 12),
                Text(
                  '${(item['temperature'] as double).round()}°',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item['rain']}%',
                  style: const TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // Informasi pengaruh cuaca terhadap irigasi
  Widget _buildIrrigationInfo(int rainProbability) {
    final bool shouldDelay = rainProbability >= 60;

    final String title = shouldDelay
        ? 'Penyiraman perlu dipertimbangkan'
        : 'Penyiraman dapat dilakukan';

    final String description = shouldDelay
        ? 'Peluang hujan mencapai $rainProbability%. Sistem dapat mempertimbangkan untuk menunda penyiraman agar air tidak berlebihan.'
        : 'Peluang hujan sebesar $rainProbability%. Penyiraman dapat dilakukan sesuai kebutuhan kelembapan tanah.';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F0EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            shouldDelay
                ? Icons.cloud_outlined
                : Icons.water_drop_outlined,
            color: mossColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Ikon berdasarkan kondisi cuaca
  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_outlined;
    if (code == 1 || code == 2) return Icons.wb_cloudy_outlined;
    if (code == 3) return Icons.cloud_outlined;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.water;
    if (code >= 95) return Icons.thunderstorm_outlined;

    return Icons.cloud_outlined;
  }
}
