
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../services/sensor_service.dart';

class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  static const Color moss = Color(0xFF2E6B4E);
  static const Color forestGreen = Color(0xFF006341);
  static const Color blackText = Color(0xFF252B26);
  static const Color mutedText = Color(0xFF718078);
  static const Color coral = Color(0xFFF26B4D);
  static const Color background = Color(0xFFF5F7F4);
  static const Color lineColor = Color(0xFFDDE5DE);
  static const Color warningBackground = Color(0xFFFCE9E4);
  static const Color normalBackground = Color(0xFFE8F0EA);
  static const Color wetBackground = Color(0xFFE8F2F7);

  static final SensorService sensorService = SensorService();

  static final DatabaseReference settingsRef =
      FirebaseDatabase.instance.ref(
    'devices/esp32_01/settings',
  );

  // Data simulasi untuk grafik.
  static const List<double> moistureData = [
    36, 35, 34, 32, 31, 30, 28
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 24),

              StreamBuilder<DatabaseEvent>(
                stream: sensorService.getSensorData(),
                builder: (context, sensorSnapshot) {
                  if (sensorSnapshot.connectionState ==
                          ConnectionState.waiting &&
                      !sensorSnapshot.hasData) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: CircularProgressIndicator(
                          color: moss,
                        ),
                      ),
                    );
                  }

                  if (sensorSnapshot.hasError) {
                    debugPrint(
                      'ERROR FIREBASE SENSOR: ${sensorSnapshot.error}',
                    );

                    return _buildMessage(
                      'Gagal mengambil data dari Firebase.',
                    );
                  }

                  if (!sensorSnapshot.hasData) {
                    return _buildMessage(
                      'Data sensor belum tersedia.',
                    );
                  }

                  final rawData =
                      sensorSnapshot.data!.snapshot.value;

                  if (rawData is! Map) {
                    return _buildMessage(
                      'Data sensor belum tersedia.',
                    );
                  }

                  final sensorData =
                      Map<dynamic, dynamic>.from(rawData);

                  final soilRaw = sensorData['soilMoisture'];
                  final temperatureRaw = sensorData['suhu'];
                  final waterRaw = sensorData['waterLevel'];

                  final int? soilMoisture =
                      soilRaw is num ? soilRaw.toInt() : null;

                  final double? temperature =
                      temperatureRaw is num
                          ? temperatureRaw.toDouble()
                          : null;

                  final int? waterLevel =
                      waterRaw is num ? waterRaw.toInt() : null;

                  if (soilMoisture == null) {
                    return _buildMessage(
                      'Data kelembapan tanah belum tersedia.',
                    );
                  }

                  if (soilMoisture < 0 || soilMoisture > 100) {
                    return _buildMessage(
                      'Data kelembapan tanah tidak valid.',
                    );
                  }

                  return StreamBuilder<DatabaseEvent>(
                    stream: settingsRef.onValue,
                    builder: (context, settingsSnapshot) {
                      if (settingsSnapshot.hasError) {
                        debugPrint(
                          'ERROR FIREBASE SETTINGS: '
                          '${settingsSnapshot.error}',
                        );

                        return _buildMessage(
                          'Gagal membaca pengaturan Firebase.',
                        );
                      }

                      if (!settingsSnapshot.hasData) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                              color: moss,
                            ),
                          ),
                        );
                      }

                      final settingsValue =
                          settingsSnapshot.data!.snapshot.value;

                      final settings = settingsValue is Map
                          ? Map<dynamic, dynamic>.from(settingsValue)
                          : <dynamic, dynamic>{};

                      final targetValue =
                          settings['targetMoisture'];

                      final int target = targetValue is num
                          ? targetValue.toInt()
                          : 40;

                      final bool automaticMode =
                          settings['automaticMode'] == true;

                      final bool needsWater =
                          soilMoisture < target;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMoistureSection(soilMoisture),

                          const SizedBox(height: 18),

                          _buildAdditionalSensorCards(
                            temperature,
                            waterLevel,
                          ),

                          const SizedBox(height: 20),

                          _buildTargetCard(
                            soilMoisture,
                            target,
                            needsWater,
                            automaticMode,
                          ),

                          const SizedBox(height: 26),

                          const Text(
                            'Tren kelembapan',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: blackText,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Grafik contoh · Data historis belum tersedia',
                            style: TextStyle(
                              fontSize: 12,
                              color: mutedText,
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Grafik dengan angka persentase.
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: lineColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kelembapan tanah (%)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: mutedText,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                SizedBox(
                                  height: 200,
                                  width: double.infinity,
                                  child: CustomPaint(
                                    painter: MoistureChartPainter(
                                      values: moistureData,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 4),

                                const Center(
                                  child: Text(
                                    'Urutan pembacaan data (simulasi)',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: mutedText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            'Pembacaan terbaru',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: blackText,
                            ),
                          ),

                          const SizedBox(height: 12),

                          _buildReadingRow(
                            'Kelembapan tanah',
                            '$soilMoisture%',
                            getStatus(soilMoisture),
                          ),

                          _buildReadingRow(
                            'Suhu',
                            temperature == null
                                ? '--'
                                : '${temperature.toStringAsFixed(1)} °C',
                            temperature == null
                                ? 'Tidak tersedia'
                                : 'Terbaca',
                          ),

                          _buildReadingRow(
                            'Water Level',
                            waterLevel == null
                                ? '--'
                                : '$waterLevel%',
                            waterLevel == null
                                ? 'Tidak tersedia'
                                : 'Terbaca',
                          ),

                          _buildReadingRow(
                            'Target kelembapan',
                            '$target%',
                            needsWater
                                ? 'Belum tercapai'
                                : 'Tercapai',
                          ),

                          const SizedBox(height: 18),

                          const Text(
                            'Nilai sensor dan target: Firebase Realtime Database',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedText,
                            ),
                          ),

                          const SizedBox(height: 4),

                          const Text(
                            'Grafik: data simulasi',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedText,
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SMART IRRIGATION',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: Color(0xFF252B26),
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Monitoring',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: blackText,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Data sensor dan kondisi kelembapan tanah',
          style: TextStyle(
            fontSize: 13,
            color: mutedText,
          ),
        ),
      ],
    );
  }

  Widget _buildMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lineColor),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          color: mutedText,
        ),
      ),
    );
  }

  Widget _buildMoistureSection(int value) {
    final status = getStatus(value);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kelembapan Tanah',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: blackText,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 46,
                  fontWeight: FontWeight.w700,
                  color: moss,
                ),
              ),

              const Padding(
                padding: EdgeInsets.only(
                  bottom: 8,
                  left: 4,
                ),
                child: Text(
                  '%',
                  style: TextStyle(
                    fontSize: 19,
                    color: mutedText,
                  ),
                ),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: value < 30
                      ? warningBackground
                      : normalBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: value < 30
                        ? coral
                        : forestGreen,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 10,
              backgroundColor: lineColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                moss,
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kering',
                style: TextStyle(
                  fontSize: 11,
                  color: mutedText,
                ),
              ),
              Text(
                'Basah',
                style: TextStyle(
                  fontSize: 11,
                  color: mutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalSensorCards(
    double? temperature,
    int? waterLevel,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildSensorCard(
            title: 'Suhu',
            value: temperature == null
                ? '--'
                : temperature.toStringAsFixed(1),
            unit: '°C',
            icon: Icons.thermostat_rounded,
            iconColor: coral,
            iconBackground: warningBackground,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _buildSensorCard(
            title: 'Water Level',
            value: waterLevel == null
                ? '--'
                : '$waterLevel',
            unit: '%',
            icon: Icons.water_drop_rounded,
            iconColor: forestGreen,
            iconBackground: normalBackground,
          ),
        ),
      ],
    );
  }

  Widget _buildSensorCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 19,
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: mutedText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w600,
                    color: blackText,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(
                  bottom: 4,
                  left: 3,
                ),
                child: Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 12,
                    color: mutedText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          const Text(
            'Data realtime',
            style: TextStyle(
              fontSize: 10,
              color: mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard(
    int moisture,
    int target,
    bool needsWater,
    bool automaticMode,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: needsWater
            ? warningBackground
            : normalBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: needsWater
              ? const Color(0xFFF3C8BC)
              : lineColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Target Kelembapan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: blackText,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            needsWater
                ? 'Kelembapan tanah di bawah target.'
                : 'Kelembapan tanah sudah mencapai target.',
            style: const TextStyle(
              fontSize: 13,
              color: blackText,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Target: $target%',
                style: const TextStyle(
                  fontSize: 12,
                  color: mutedText,
                ),
              ),

              Text(
                automaticMode
                    ? 'Mode Otomatis Aktif'
                    : 'Mode Manual',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: automaticMode
                      ? forestGreen
                      : mutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReadingRow(
    String title,
    String value,
    String status,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: lineColor,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: mutedText,
              ),
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: blackText,
            ),
          ),

          const SizedBox(width: 10),

          Text(
            status,
            style: const TextStyle(
              fontSize: 11,
              color: forestGreen,
            ),
          ),
        ],
      ),
    );
  }

  String getStatus(int value) {
    if (value < 30) {
      return 'Kering';
    } else if (value < 60) {
      return 'Normal';
    } else {
      return 'Basah';
    }
  }
}

// ======================================================
// GRAFIK KELEMBAPAN TANAH
// ======================================================

class MoistureChartPainter extends CustomPainter {
  final List<double> values;

  MoistureChartPainter({
    required this.values,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const double leftPadding = 42;
    const double rightPadding = 8;
    const double topPadding = 12;
    const double bottomPadding = 30;

    final chartWidth =
        size.width - leftPadding - rightPadding;

    final chartHeight =
        size.height - topPadding - bottomPadding;

    final gridPaint = Paint()
      ..color = MonitoringScreen.lineColor
      ..strokeWidth = 1;

    final chartPaint = Paint()
      ..color = MonitoringScreen.moss
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = MonitoringScreen.moss.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final pointPaint = Paint()
      ..color = MonitoringScreen.moss
      ..style = PaintingStyle.fill;

    const labelStyle = TextStyle(
      fontSize: 10,
      color: MonitoringScreen.mutedText,
    );

    // Angka sumbu Y dan garis bantu.
    for (int value = 0; value <= 100; value += 20) {
      final y = topPadding +
          chartHeight -
          (value / 100) * chartHeight;

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$value%',
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          leftPadding - textPainter.width - 8,
          y - textPainter.height / 2,
        ),
      );
    }

    // Menghitung titik grafik.
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? leftPadding + chartWidth / 2
          : leftPadding +
              (chartWidth / (values.length - 1)) * i;

      final safeValue = values[i].clamp(0.0, 100.0);

      final y = topPadding +
          chartHeight -
          (safeValue / 100) * chartHeight;

      points.add(Offset(x, y));
    }

    // Menggambar garis grafik.
    final path = Path();

    path.moveTo(
      points.first.dx,
      points.first.dy,
    );

    for (int i = 1; i < points.length; i++) {
      path.lineTo(
        points[i].dx,
        points[i].dy,
      );
    }

    // Area warna di bawah grafik.
    final fillPath = Path.from(path)
      ..lineTo(
        points.last.dx,
        topPadding + chartHeight,
      )
      ..lineTo(
        points.first.dx,
        topPadding + chartHeight,
      )
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, chartPaint);

    // Titik, angka nilai, dan urutan pembacaan.
    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      canvas.drawCircle(
        point,
        3.5,
        pointPaint,
      );

      final valuePainter = TextPainter(
        text: TextSpan(
          text: '${values[i].toInt()}%',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: MonitoringScreen.forestGreen,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      valuePainter.layout();

      valuePainter.paint(
        canvas,
        Offset(
          point.dx - valuePainter.width / 2,
          point.dy - valuePainter.height - 7,
        ),
      );

      final xPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      );

      xPainter.layout();

      xPainter.paint(
        canvas,
        Offset(
          point.dx - xPainter.width / 2,
          topPadding + chartHeight + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant MoistureChartPainter oldDelegate,
  ) {
    if (oldDelegate.values.length != values.length) {
      return true;
    }

    for (int i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) {
        return true;
      }
    }

    return false;
  }
}
