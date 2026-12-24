
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class IrrigationScreen extends StatefulWidget {
  const IrrigationScreen({super.key});

  @override
  State<IrrigationScreen> createState() => _IrrigationScreenState();
}

class _IrrigationScreenState extends State<IrrigationScreen> {
  final DatabaseReference pumpRef =
      FirebaseDatabase.instance.ref('devices/esp32_01/control/pump');

  final DatabaseReference settingsRef =
      FirebaseDatabase.instance.ref('devices/esp32_01/settings');

  final DatabaseReference historyRef =
      FirebaseDatabase.instance.ref('devices/esp32_01/history/pump');

  double moistureTarget = 40;

  bool isSavingPump = false;
  bool isLoadingTarget = true;
  bool isSavingAutomatic = false;

  String? message;

  static const Color backgroundColor = Color(0xFFFAFBF9);
  static const Color primaryColor = Color(0xFF006341);
  static const Color mossColor = Color(0xFF2E6B4E);
  static const Color lightGreen = Color(0xFFE8F0EA);
  static const Color textColor = Color(0xFF252B26);
  static const Color secondaryTextColor = Color(0xFF718078);

  @override
  void initState() {
    super.initState();
    loadTarget();
  }

  Future<void> loadTarget() async {
    try {
      final snapshot = await settingsRef.child('targetMoisture').get();

      if (snapshot.exists && snapshot.value is num) {
        if (mounted) {
          setState(() {
            moistureTarget =
                (snapshot.value as num).toDouble().clamp(20.0, 80.0);
          });
        }
      }
    } catch (e) {
      debugPrint('Gagal membaca target kelembapan: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingTarget = false;
        });
      }
    }
  }

  Future<void> saveTarget(double value) async {
    try {
      await settingsRef.update({
        'targetMoisture': value.round(),
      });

      if (mounted) {
        setState(() {
          message = 'Target kelembapan berhasil disimpan.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          message = 'Gagal menyimpan target kelembapan.';
        });
      }
      debugPrint('Gagal menyimpan target: $e');
    }
  }

  Future<void> togglePump(bool currentStatus) async {
    if (isSavingPump) return;

    final newStatus = !currentStatus;

    setState(() {
      isSavingPump = true;
      message = null;
    });

    try {
      await pumpRef.set(newStatus);

      await historyRef.push().set({
        'status': newStatus,
        'timestamp': ServerValue.timestamp,
        'source': 'app',
      });

      if (mounted) {
        setState(() {
          message = newStatus
              ? 'Perintah pompa ON berhasil dikirim.'
              : 'Perintah pompa OFF berhasil dikirim.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          message = 'Gagal mengirim perintah pompa.';
        });
      }

      debugPrint('Gagal mengubah pompa: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSavingPump = false;
        });
      }
    }
  }

  Future<void> toggleAutomaticMode(bool value) async {
    if (isSavingAutomatic) return;

    setState(() {
      isSavingAutomatic = true;
      message = null;
    });

    try {
      await settingsRef.update({
        'automaticMode': value,
      });

      if (mounted) {
        setState(() {
          message = value
              ? 'Mode otomatis berhasil diaktifkan.'
              : 'Mode otomatis berhasil dimatikan.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          message = 'Gagal mengubah mode otomatis.';
        });
      }

      debugPrint('Gagal mengubah mode otomatis: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSavingAutomatic = false;
        });
      }
    }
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
                'Irigasi',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Atur dan kendalikan penyiraman tanaman',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                ),
              ),

              const SizedBox(height: 24),

              StreamBuilder<DatabaseEvent>(
                stream: pumpRef.onValue,
                builder: (context, pumpSnapshot) {
                  final pumpValue = pumpSnapshot.data?.snapshot.value;
                  final pumpIsOn = pumpValue == true;

                  return StreamBuilder<DatabaseEvent>(
                    stream: settingsRef.child('automaticMode').onValue,
                    builder: (context, automaticSnapshot) {
                      final automaticMode =
                          automaticSnapshot.data?.snapshot.value == true;

                      final isAutomaticLoading =
                          automaticSnapshot.connectionState ==
                                  ConnectionState.waiting &&
                              !automaticSnapshot.hasData;

                      return _buildPumpCard(
                        pumpIsOn: pumpIsOn,
                        automaticMode: automaticMode,
                        hasError: pumpSnapshot.hasError ||
                            automaticSnapshot.hasError,
                        isWaiting: pumpSnapshot.connectionState ==
                                ConnectionState.waiting &&
                            !pumpSnapshot.hasData,
                        isAutomaticLoading: isAutomaticLoading,
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Pengaturan Penyiraman',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 12),

              _buildSettingsCard(),

              const SizedBox(height: 20),

              const Text(
                'Mode Irigasi',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 12),

              _buildModeCard(),

              if (message != null) ...[
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              const Center(
                child: Text(
                  'Perintah pompa dan pengaturan tersimpan melalui Firebase',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPumpCard({
    required bool pumpIsOn,
    required bool automaticMode,
    required bool hasError,
    required bool isWaiting,
    required bool isAutomaticLoading,
  }) {
    final manualDisabled = automaticMode ||
        isAutomaticLoading ||
        isSavingPump ||
        hasError ||
        isWaiting;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  size: 26,
                  color: mossColor,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pompa Air',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      hasError
                          ? 'Gagal membaca status pompa'
                          : isWaiting
                              ? 'Memuat status pompa...'
                              : pumpIsOn
                                  ? 'Pompa sedang aktif'
                                  : 'Pompa tidak aktif',
                      style: const TextStyle(
                        fontSize: 13,
                        color: secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  pumpIsOn ? 'ON' : 'OFF',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pumpIsOn
                        ? primaryColor
                        : secondaryTextColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: manualDisabled
                  ? null
                  : () => togglePump(pumpIsOn),
              style: ElevatedButton.styleFrom(
                backgroundColor: pumpIsOn
                    ? Colors.white
                    : primaryColor,
                foregroundColor:
                    pumpIsOn ? primaryColor : Colors.white,
                disabledBackgroundColor:
                    const Color(0xFFDDE7DE),
                disabledForegroundColor:
                    secondaryTextColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isSavingPump
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      automaticMode
                          ? 'Dikendalikan Otomatis'
                          : pumpIsOn
                              ? 'Matikan Pompa'
                              : 'Nyalakan Pompa',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),

          if (automaticMode) ...[
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 15,
                  color: secondaryTextColor,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Kontrol manual dinonaktifkan selama mode otomatis aktif.',
                    style: TextStyle(
                      fontSize: 11,
                      color: secondaryTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target kelembapan tanah',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pompa aktif saat tanah kering',
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),

              Text(
                '${moistureTarget.round()}%',
                style: const TextStyle(
                  fontSize: 18,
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
            inactiveColor: const Color(0xFFD1DFD4),
            onChanged: isLoadingTarget
                ? null
                : (value) {
                    setState(() {
                      moistureTarget = value;
                    });
                  },
            onChangeEnd: saveTarget,
          ),

          const Text(
            'Target ini tersimpan di Firebase.',
            style: TextStyle(
              fontSize: 11,
              color: secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeCard() {
    return StreamBuilder<DatabaseEvent>(
      stream: settingsRef.child('automaticMode').onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        final automaticMode = value == true;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.settings_suggest_outlined,
                    size: 25,
                    color: Colors.white,
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Text(
                      'Mode Otomatis',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  Switch(
                    value: automaticMode,
                    onChanged: snapshot.hasError ||
                            isSavingAutomatic ||
                            !snapshot.hasData
                        ? null
                        : toggleAutomaticMode,
                    activeColor: Colors.white,
                    activeTrackColor: const Color(0xFF9CC5A8),
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFF718078),
                    trackOutlineColor:
                        WidgetStateProperty.all(Colors.white),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  snapshot.hasError
                      ? 'Gagal membaca mode otomatis.'
                      : automaticMode
                          ? 'Mode otomatis sedang aktif.'
                          : 'Mode otomatis sedang nonaktif.',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Sistem dapat menentukan penyiraman berdasarkan '
                'kelembapan tanah dan kondisi cuaca. '
                'Pengendalian otomatis oleh ESP32 perlu '
                'diaktifkan melalui program perangkat.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.white70,
                ),
              ),

              if (isSavingAutomatic) ...[
                const SizedBox(height: 8),
                const Text(
                  'Menyimpan pengaturan...',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
