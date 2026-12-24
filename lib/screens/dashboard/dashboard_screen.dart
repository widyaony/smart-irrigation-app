
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../services/weather_service.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onSettingsTap;
  final VoidCallback onWeatherTap;
  final VoidCallback onIrrigationTap;

  const DashboardScreen({
    super.key,
    required this.onSettingsTap,
    required this.onWeatherTap,
    required this.onIrrigationTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color moss = Color(0xFF2E6B4E);
  static const Color blackText = Color(0xFF252B26);
  static const Color mutedText = Color(0xFF718078);
  static const Color coral = Color(0xFFF26B4D);
  static const Color background = Color(0xFFFAFBF9);

  late Future<Map<String, dynamic>> weatherFuture;

  // Referensi Firebase tetap menggunakan path sebelumnya.
  final DatabaseReference connectionRef =
      FirebaseDatabase.instance.ref(
    'devices/esp32_01/status/connected',
  );

  final DatabaseReference pumpRef =
      FirebaseDatabase.instance.ref(
    'devices/esp32_01/control/pump',
  );

  final DatabaseReference modeRef =
      FirebaseDatabase.instance.ref(
    'devices/esp32_01/settings/automaticMode',
  );

  @override
  void initState() {
    super.initState();
    weatherFuture = WeatherService().getWeather();
  }

  void refreshWeather() {
    setState(() {
      weatherFuture = WeatherService().getWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: background,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SMART IRRIGATION',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: Color(0xFF252B26),
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Beranda',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                            color: blackText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Pantau kondisi sistem irigasi Anda.',
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: const Color(0xFFEAF1EC),
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      onTap: widget.onSettingsTap,
                      borderRadius: BorderRadius.circular(15),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.settings_outlined,
                          color: moss,
                          size: 23,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 27),

              // STATUS PERANGKAT
              const _SectionTitle(
                title: 'Status perangkat',
                subtitle: 'Kondisi koneksi perangkat saat ini',
              ),

              const SizedBox(height: 12),

              StreamBuilder<DatabaseEvent>(
                stream: connectionRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const _ConnectionCard(
                      connected: false,
                      loading: false,
                      error: true,
                    );
                  }

                  if (!snapshot.hasData) {
                    return const _ConnectionCard(
                      connected: false,
                      loading: true,
                    );
                  }

                  final connected =
                      snapshot.data!.snapshot.value == true;

                  return _ConnectionCard(
                    connected: connected,
                    loading: false,
                  );
                },
              ),

              const SizedBox(height: 27),

              // KONTROL IRIGASI
              _SectionTitle(
                title: 'Kontrol irigasi',
                subtitle: 'Ringkasan kondisi pengairan',
                actionText: 'Lihat detail',
                onActionTap: widget.onIrrigationTap,
              ),

              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: StreamBuilder<DatabaseEvent>(
                      stream: pumpRef.onValue,
                      builder: (context, snapshot) {
                        if (snapshot.hasError || !snapshot.hasData) {
                          return _ControlCard(
                            icon: Icons.water_drop_outlined,
                            title: 'Pompa',
                            value: snapshot.hasError
                                ? 'Tidak tersedia'
                                : 'Memuat...',
                            subtitle: 'Ketuk untuk melihat detail',
                            color: mutedText,
                            backgroundColor:
                                const Color(0xFFF0F2F0),
                            onTap: widget.onIrrigationTap,
                          );
                        }

                        final pumpIsOn =
                            snapshot.data!.snapshot.value == true;

                        return _ControlCard(
                          icon: Icons.water_drop_outlined,
                          title: 'Pompa',
                          value: pumpIsOn ? 'Aktif' : 'Tidak aktif',
                          subtitle: pumpIsOn
                              ? 'Pompa sedang menyala'
                              : 'Pompa sedang mati',
                          color: pumpIsOn ? moss : mutedText,
                          backgroundColor: pumpIsOn
                              ? const Color(0xFFE8F2EB)
                              : const Color(0xFFF0F2F0),
                          onTap: widget.onIrrigationTap,
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: StreamBuilder<DatabaseEvent>(
                      stream: modeRef.onValue,
                      builder: (context, snapshot) {
                        if (snapshot.hasError || !snapshot.hasData) {
                          return _ControlCard(
                            icon: Icons.tune,
                            title: 'Mode irigasi',
                            value: snapshot.hasError
                                ? 'Tidak tersedia'
                                : 'Memuat...',
                            subtitle: 'Ketuk untuk melihat detail',
                            color: mutedText,
                            backgroundColor:
                                const Color(0xFFF0F2F0),
                            onTap: widget.onIrrigationTap,
                          );
                        }

                        final automatic =
                            snapshot.data!.snapshot.value == true;

                        return _ControlCard(
                          icon: automatic
                              ? Icons.autorenew
                              : Icons.touch_app_outlined,
                          title: 'Mode irigasi',
                          value: automatic ? 'Otomatis' : 'Manual',
                          subtitle: automatic
                              ? 'Diatur oleh sistem'
                              : 'Dikendalikan pengguna',
                          color: automatic ? moss : coral,
                          backgroundColor: automatic
                              ? const Color(0xFFE8F2EB)
                              : const Color(0xFFFCEDE8),
                          onTap: widget.onIrrigationTap,
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 27),

              // KONDISI CUACA
              Row(
                children: [
                  const Expanded(
                    child: _SectionTitle(
                      title: 'Kondisi cuaca',
                      subtitle: 'Informasi cuaca terkini',
                    ),
                  ),
                  IconButton(
                    onPressed: refreshWeather,
                    tooltip: 'Perbarui cuaca',
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: moss,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              FutureBuilder<Map<String, dynamic>>(
                future: weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const _WeatherLoadingCard();
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return _WeatherErrorCard(
                      onTap: widget.onWeatherTap,
                    );
                  }

                  final data = snapshot.data!;
                  final current = data['current'];

                  if (current is! Map) {
                    return _WeatherErrorCard(
                      onTap: widget.onWeatherTap,
                    );
                  }

                  final temperature =
                      current['temperature_2m'] is num
                          ? (current['temperature_2m'] as num).round()
                          : null;

                  final humidity =
                      current['relative_humidity_2m'] is num
                          ? (current['relative_humidity_2m'] as num)
                              .round()
                          : null;

                  final code = current['weather_code'] is num
                      ? (current['weather_code'] as num).toInt()
                      : null;

                  final description = code != null
                      ? WeatherService.getWeatherDescription(code)
                      : 'Informasi tidak tersedia';

                  int? rainProbability;
                  final daily = data['daily'];

                  if (daily is Map &&
                      daily['precipitation_probability_max'] is List) {
                    final probabilities =
                        daily['precipitation_probability_max'] as List;

                    if (probabilities.isNotEmpty &&
                        probabilities.first is num) {
                      rainProbability =
                          (probabilities.first as num).toInt();
                    }
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WeatherCard(
                        temperature: temperature,
                        humidity: humidity,
                        description: description,
                        onTap: widget.onWeatherTap,
                      ),

                      if (rainProbability != null) ...[
                        const SizedBox(height: 12),
                        _RainCard(
                          probability: rainProbability,
                          onTap: widget.onWeatherTap,
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // INFORMASI SISTEM
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EC),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: moss,
                      size: 21,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Informasi sistem',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: blackText,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Pantau data sensor secara lebih lengkap '
                            'melalui tab Monitor dan atur penyiraman '
                            'melalui tab Irigasi.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// JUDUL BAGIAN
// ======================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onActionTap;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF252B26),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF718078),
                ),
              ),
            ],
          ),
        ),
        if (actionText != null)
          TextButton(
            onPressed: onActionTap,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF2E6B4E),
              padding: EdgeInsets.zero,
            ),
            child: Text(
              actionText!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// ======================================================
// KARTU STATUS KONEKSI
// ======================================================

class _ConnectionCard extends StatelessWidget {
  final bool connected;
  final bool loading;
  final bool error;

  const _ConnectionCard({
    required this.connected,
    required this.loading,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = loading
        ? const Color(0xFF718078)
        : connected
            ? const Color(0xFF2E6B4E)
            : const Color(0xFFF26B4D);

    final String title = loading
        ? 'Memeriksa koneksi...'
        : error
            ? 'Koneksi tidak tersedia'
            : connected
                ? 'ESP32-S3 Terhubung'
                : 'ESP32-S3 Tidak Terhubung';

    final String subtitle = loading
        ? 'Sedang mengambil status perangkat'
        : error
            ? 'Tidak dapat membaca data Firebase'
            : connected
                ? 'Perangkat terhubung ke Firebase'
                : 'Periksa daya dan koneksi perangkat';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7ECE8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.11),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              loading
                  ? Icons.wifi_find_rounded
                  : connected
                      ? Icons.wifi_rounded
                      : Icons.wifi_off_rounded,
              color: color,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF252B26),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF718078),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// KARTU KONTROL POMPA DAN MODE
// ======================================================

class _ControlCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _ControlCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 165,
          ),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE7ECE8),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF718078),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: Color(0xFF718078),
                ),
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: Color(0xFF718078),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// KARTU CUACA
// ======================================================

class _WeatherCard extends StatelessWidget {
  final int? temperature;
  final int? humidity;
  final String description;
  final VoidCallback onTap;

  const _WeatherCard({
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE7ECE8),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EC),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.cloud_outlined,
                  color: Color(0xFF2E6B4E),
                  size: 29,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      temperature != null ? '$temperature°C' : '--°C',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF252B26),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF718078),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 43,
                color: const Color(0xFFE7ECE8),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.water_drop_outlined,
                    size: 20,
                    color: Color(0xFF2E6B4E),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    humidity != null ? '$humidity%' : '--%',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF252B26),
                    ),
                  ),
                  const Text(
                    'Kelembapan',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF718078),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF718078),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// KARTU PELUANG HUJAN
// ======================================================

class _RainCard extends StatelessWidget {
  final int probability;
  final VoidCallback onTap;

  const _RainCard({
    required this.probability,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool highProbability = probability >= 60;

    final Color color = highProbability
        ? const Color(0xFFF26B4D)
        : const Color(0xFF2E6B4E);

    final Color cardColor = highProbability
        ? const Color(0xFFFCEDE8)
        : const Color(0xFFEAF1EC);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.cloud_outlined,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      highProbability
                          ? 'Peluang hujan tinggi'
                          : 'Peluang hujan rendah',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF252B26),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Peluang hujan hari ini $probability%. '
                      'Ketuk untuk melihat detail cuaca.',
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Color(0xFF718078),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$probability%',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// LOADING DAN ERROR CUACA
// ======================================================

class _WeatherLoadingCard extends StatelessWidget {
  const _WeatherLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE7ECE8),
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 21,
            height: 21,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF2E6B4E),
            ),
          ),
          SizedBox(width: 13),
          Text(
            'Memuat informasi cuaca...',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF718078),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherErrorCard extends StatelessWidget {
  final VoidCallback onTap;

  const _WeatherErrorCard({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE7ECE8),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.cloud_off_outlined,
                color: Color(0xFFF26B4D),
                size: 25,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Informasi cuaca belum tersedia. '
                  'Ketuk untuk membuka halaman Cuaca.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFF718078),
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF718078),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
