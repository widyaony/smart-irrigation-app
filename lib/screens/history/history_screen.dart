
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const Color backgroundColor = Color(0xFFFAFBF9);
  static const Color primaryColor = Color(0xFF006341);
  static const Color mossColor = Color(0xFF2E6B4E);
  static const Color coralColor = Color(0xFFF26B4D);
  static const Color textColor = Color(0xFF252B26);
  static const Color secondaryTextColor = Color(0xFF718078);
  static const Color lightGreen = Color(0xFFE8F0EA);
  static const Color lightCoral = Color(0xFFFCE9E4);

  static const String historyPath =
      'devices/esp32_01/history/pump';

  String formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final activityDate = DateTime(date.year, date.month, date.day);

    if (activityDate == today) {
      return 'Hari ini';
    }

    if (activityDate == yesterday) {
      return 'Kemarin';
    }

    return '${date.day} ${monthName(date.month)}';
  }

  String monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];

    return months[month - 1];
  }

  String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final historyQuery = FirebaseDatabase.instance
        .ref(historyPath)
        .orderByChild('timestamp')
        .limitToLast(30);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: StreamBuilder<DatabaseEvent>(
          stream: historyQuery.onValue,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Gagal mengambil data riwayat',
                  style: TextStyle(color: textColor),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              );
            }

            final data = snapshot.data?.snapshot.value;

            List<Map<String, dynamic>> history = [];

            if (data is Map) {
              data.forEach((key, value) {
                if (value is Map) {
                  final item = Map<String, dynamic>.from(value);

                  history.add({
                    ...item,
                    'key': key.toString(),
                  });
                }
              });
            }

            history.sort((a, b) {
              final timeA =
                  (a['timestamp'] as num?)?.toInt() ?? 0;
              final timeB =
                  (b['timestamp'] as num?)?.toInt() ?? 0;

              return timeB.compareTo(timeA);
            });

            final sevenDaysAgo = DateTime.now()
                .subtract(const Duration(days: 7))
                .millisecondsSinceEpoch;

            final totalPenyiraman = history.where((item) {
              final timestamp =
                  (item['timestamp'] as num?)?.toInt() ?? 0;

              return item['status'] == true &&
                  timestamp >= sevenDaysAgo;
            }).length;

            return SingleChildScrollView(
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
                    'Riwayat',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Catatan aktivitas penyiraman tanaman',
                    style: TextStyle(
                      fontSize: 13,
                      color: secondaryTextColor,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _buildSummaryCard(totalPenyiraman),

                  const SizedBox(height: 24),

                  const Text(
                    'Aktivitas Terbaru',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildHistoryList(history),

                  const SizedBox(height: 16),

                  const Center(
                    child: Text(
                      'Data aktivitas tersimpan di Firebase',
                      style: TextStyle(
                        fontSize: 11,
                        color: secondaryTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Pompa Dinyalakan',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '$total kali',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Dalam 7 hari terakhir',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.history,
            size: 58,
            color: Color(0xFFDCE9DF),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<Map<String, dynamic>> history) {
    if (history.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.history,
              size: 42,
              color: Color(0xFFB8C4BA),
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada riwayat aktivitas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Aktivitas pompa akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: history.map((item) {
          final isActive = item['status'] == true;
          final timestamp =
              (item['timestamp'] as num?)?.toInt() ?? 0;

          final title = isActive
              ? 'Pompa dinyalakan'
              : 'Pompa dimatikan';

          final description = isActive
              ? 'Sistem mulai melakukan penyiraman'
              : 'Aktivitas penyiraman dihentikan';

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isActive ? lightGreen : lightCoral,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isActive
                        ? Icons.water_drop_outlined
                        : Icons.power_settings_new,
                    size: 22,
                    color: isActive ? mossColor : coralColor,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: secondaryTextColor,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        '${formatDate(timestamp)} · ${formatTime(timestamp)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                Text(
                  isActive ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? primaryColor
                        : secondaryTextColor,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
