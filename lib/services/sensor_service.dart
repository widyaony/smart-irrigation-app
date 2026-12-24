
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SensorService {
  final DatabaseReference sensorRef =
      FirebaseDatabase.instance.ref('devices/esp32_01/sensor');

  // Mengambil seluruh data sensor untuk halaman Monitor
  Stream<DatabaseEvent> getSensorData() {
    return sensorRef.onValue;
  }

  // Mengambil kelembapan tanah untuk halaman Dashboard
  Stream<int?> getSoilMoisture() {
    return sensorRef.child('soilMoisture').onValue.map((event) {
      final value = event.snapshot.value;

      debugPrint('DEBUG SOIL MOISTURE: $value');

      if (value is num) {
        return value.toInt();
      }

      return null;
    });
  }
}
