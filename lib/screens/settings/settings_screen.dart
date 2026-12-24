
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SettingsScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color backgroundColor = Color(0xFFFAFBF9);
  static const Color primaryColor = Color(0xFF006341);
  static const Color mossColor = Color(0xFF2E6B4E);
  static const Color textColor = Color(0xFF252B26);
  static const Color secondaryTextColor = Color(0xFF718078);
  static const Color cardColor = Color(0xFFE8F0EA);

  final DatabaseReference settingsRef =
      FirebaseDatabase.instance.ref('devices/esp32_01/settings');

  double moistureTarget = 40;
  bool automaticMode = true;
  bool notificationsEnabled = true;
  bool rainNotification = true;

  bool isLoading = true;
  String saveStatus = 'Memuat pengaturan...';
  bool saveError = false;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  // Membaca pengaturan dari Firebase
  Future<void> loadSettings() async {
    try {
      final snapshot = await settingsRef.get();

      if (snapshot.exists && snapshot.value is Map) {
        final data = Map<dynamic, dynamic>.from(
          snapshot.value as Map,
        );

        if (!mounted) return;

        setState(() {
          moistureTarget =
              (data['targetMoisture'] as num?)?.toDouble() ?? 40;

          automaticMode =
              data['automaticMode'] as bool? ?? true;

          notificationsEnabled =
              data['notificationsEnabled'] as bool? ?? true;

          rainNotification =
              data['rainNotification'] as bool? ?? true;

          isLoading = false;
          saveStatus = 'Pengaturan tersinkron dengan Firebase';
          saveError = false;
        });
      } else {
        if (!mounted) return;

        setState(() {
          isLoading = false;
          saveStatus = 'Pengaturan siap disimpan';
          saveError = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        saveStatus = 'Gagal memuat pengaturan Firebase';
        saveError = true;
      });
    }
  }

  // Menyimpan pengaturan ke Firebase
  Future<void> saveSettings() async {
    setState(() {
      saveStatus = 'Menyimpan pengaturan...';
      saveError = false;
    });

    try {
      await settingsRef.update({
        'targetMoisture': moistureTarget.round(),
        'automaticMode': automaticMode,
        'notificationsEnabled': notificationsEnabled,
        'rainNotification': rainNotification,
      });

      if (!mounted) return;

      setState(() {
        saveStatus = 'Pengaturan berhasil disimpan';
        saveError = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        saveStatus = 'Gagal menyimpan pengaturan ke Firebase';
        saveError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 32,
                    height: 40,
                    child: IconButton(
                      onPressed: widget.onBack,
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 24,
                        color: textColor,
                      ),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Pengaturan',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              const Text(
                'SMART IRRIGATION',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF252B26),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Atur preferensi sistem irigasi',
                style: TextStyle(
                  fontSize: 14,
                  color: secondaryTextColor,
                ),
              ),

              const SizedBox(height: 24),

              _buildMoistureSettings(),

              const SizedBox(height: 18),

              _buildIrrigationSettings(),

              const SizedBox(height: 18),

              _buildNotificationSettings(),

              const SizedBox(height: 18),

              _buildAboutCard(),

              const SizedBox(height: 18),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isLoading)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryColor,
                        ),
                      )
                    else
                      Icon(
                        saveError
                            ? Icons.error_outline
                            : Icons.cloud_done_outlined,
                        size: 16,
                        color: saveError
                            ? Colors.red
                            : primaryColor,
                      ),

                    const SizedBox(width: 7),

                    Flexible(
                      child: Text(
                        saveStatus,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: saveError
                              ? Colors.red
                              : secondaryTextColor,
                        ),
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

  // Pengaturan kelembapan tanah
  Widget _buildMoistureSettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kelembapan Tanah',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Tentukan batas kelembapan untuk penyiraman.',
            style: TextStyle(
              fontSize: 13,
              color: secondaryTextColor,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Target kelembapan',
                style: TextStyle(
                  fontSize: 14,
                  color: textColor,
                ),
              ),
              Text(
                '${moistureTarget.round()}%',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: primaryColor,
                ),
              ),
            ],
          ),

          Slider(
            value: moistureTarget,
            min: 20,
            max: 80,
            divisions: 12,
            activeColor: primaryColor,
            inactiveColor: const Color(0xFFD1DED3),
            onChanged: isLoading
                ? null
                : (value) {
                    setState(() {
                      moistureTarget = value;
                    });
                  },
            onChangeEnd: isLoading
                ? null
                : (value) {
                    saveSettings();
                  },
          ),
        ],
      ),
    );
  }

  // Pengaturan mode irigasi
  Widget _buildIrrigationSettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mode Irigasi',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Pilih cara kerja sistem penyiraman.',
            style: TextStyle(
              fontSize: 13,
              color: secondaryTextColor,
            ),
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: primaryColor,
            activeTrackColor: const Color(0xFFB7CEBB),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: secondaryTextColor,
            title: const Text(
              'Mode Otomatis',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            subtitle: Text(
              automaticMode
                  ? 'Sistem mengatur penyiraman otomatis'
                  : 'Penyiraman dilakukan secara manual',
              style: const TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
            value: automaticMode,
            onChanged: isLoading
                ? null
                : (value) {
                    setState(() {
                      automaticMode = value;
                    });
                    saveSettings();
                  },
          ),
        ],
      ),
    );
  }

  // Pengaturan notifikasi
  Widget _buildNotificationSettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notifikasi',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: primaryColor,
            activeTrackColor: const Color(0xFFB7CEBB),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: secondaryTextColor,
            title: const Text(
              'Notifikasi sistem',
              style: TextStyle(
                fontSize: 14,
                color: textColor,
              ),
            ),
            subtitle: const Text(
              'Informasi aktivitas irigasi',
              style: TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
            value: notificationsEnabled,
            onChanged: isLoading
                ? null
                : (value) {
                    setState(() {
                      notificationsEnabled = value;
                    });

                    if (!value) {
                      rainNotification = false;
                    }

                    saveSettings();
                  },
          ),

          const Divider(
            height: 16,
            color: Color(0xFFD1DED3),
          ),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: primaryColor,
            activeTrackColor: const Color(0xFFB7CEBB),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: secondaryTextColor,
            title: const Text(
              'Peringatan cuaca',
              style: TextStyle(
                fontSize: 14,
                color: textColor,
              ),
            ),
            subtitle: const Text(
              'Informasi peluang hujan',
              style: TextStyle(
                fontSize: 12,
                color: secondaryTextColor,
              ),
            ),
            value: rainNotification,
            onChanged: isLoading || !notificationsEnabled
                ? null
                : (value) {
                    setState(() {
                      rainNotification = value;
                    });
                    saveSettings();
                  },
          ),
        ],
      ),
    );
  }

  // Informasi aplikasi
  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.eco_outlined,
            size: 30,
            color: mossColor,
          ),

          SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Irrigation',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Aplikasi monitoring dan pengelolaan irigasi tanaman.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: secondaryTextColor,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Versi 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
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
}
