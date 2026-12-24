
import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  static const String baseUrl =
      'https://api.open-meteo.com/v1/forecast';

  // Koordinat tetap Politeknik Negeri MAdiun Kampus 1
  static const double latitude = -7.6476630;
  static const double longitude = 111.5263740;

  // Mengambil data cuaca berdasarkan koordinat lokasi kebun
  Future<Map<String, dynamic>> getWeather() async {
    final url = Uri.parse(baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,precipitation,cloud_cover',
        'hourly':
            'temperature_2m,precipitation_probability,weather_code',
        'daily':
            'temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
        'forecast_days': '1',
      },
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'Gagal mengambil data cuaca. Kode: ${response.statusCode}',
      );
    }
  }

  // Mengubah kode cuaca menjadi tulisan Indonesia
  static String getWeatherDescription(int code) {
    if (code == 0) return 'Cerah';
    if (code == 1) return 'Cerah Berawan';
    if (code == 2) return 'Berawan Sebagian';
    if (code == 3) return 'Berawan';
    if (code == 45 || code == 48) return 'Berkabut';
    if (code >= 51 && code <= 57) return 'Gerimis';
    if (code >= 61 && code <= 67) return 'Hujan';
    if (code >= 71 && code <= 77) return 'Hujan Salju';
    if (code >= 80 && code <= 82) return 'Hujan Deras';
    if (code >= 85 && code <= 86) return 'Hujan Salju';
    if (code >= 95 && code <= 99) return 'Badai Petir';

    return 'Tidak diketahui';
  }
}
