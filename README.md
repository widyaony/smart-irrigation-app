
# Smart Irrigation

Smart Irrigation merupakan aplikasi mobile berbasis Flutter yang dikembangkan untuk mendukung sistem penyiraman tanaman otomatis berbasis Internet of Things (IoT).

Aplikasi ini digunakan untuk memantau kondisi tanaman, melihat informasi cuaca, serta mengatur sistem irigasi melalui integrasi dengan Firebase Realtime Database dan perangkat ESP32-S3.

## Fitur Aplikasi

- **Beranda** — Menampilkan ringkasan informasi kondisi sistem irigasi.
- **Monitoring** — Memantau data sensor seperti kelembapan tanah, suhu, dan kelembapan udara.
- **Cuaca** — Menampilkan informasi kondisi cuaca.
- **Irigasi** — Mengatur penyiraman tanaman melalui mode otomatis maupun manual.
- **Riwayat** — Melihat catatan aktivitas penyiraman.
- **Pengaturan** — Mengatur preferensi sistem irigasi.

## Teknologi yang Digunakan

- Flutter
- Dart
- Firebase Realtime Database
- ESP32-S3 (integrasi perangkat IoT)

## Struktur Repository

Repository ini berisi source code aplikasi mobile Flutter. Source code perangkat keras ESP32-S3 tidak disertakan dalam repository ini.

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK sudah terpasang.
2. Clone repository ini:

   ```bash
   git clone [URL_REPOSITORY_GITHUB]
   ```

3. Masuk ke folder project:

   ```bash
   cd smart_irrigation
   ```

4. Install dependencies:

   ```bash
   flutter pub get
   ```

5. Jalankan aplikasi:

   ```bash
   flutter run
   ```

Pastikan konfigurasi Firebase sudah disiapkan agar aplikasi dapat terhubung dengan layanan Firebase Realtime Database.

## Status Project

Project perkuliahan — Pengembangan aplikasi mobile untuk sistem Smart Irrigation berbasis IoT.
