
import 'package:flutter/material.dart';

import 'dashboard/dashboard_screen.dart';
import 'monitoring/monitoring_screen.dart';
import 'weather/weather_screen.dart';
import 'irrigation/irrigation_screen.dart';
import 'history/history_screen.dart';
import 'settings/settings_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  bool showSettings = false;

  final List<String> titles = [
    'Beranda',
    'Monitor',
    'Cuaca',
    'Irigasi',
    'Riwayat',
  ];

  final List<IconData> icons = [
    Icons.home_outlined,
    Icons.show_chart,
    Icons.cloud_outlined,
    Icons.water_drop_outlined,
    Icons.history,
  ];

  void openSettings() {
    setState(() {
      showSettings = true;
    });
  }

  void closeSettings() {
    setState(() {
      showSettings = false;
    });
  }

  void openWeather() {
    setState(() {
      selectedIndex = 2;
      showSettings = false;
    });
  }

  void openIrrigation() {
    setState(() {
      selectedIndex = 3;
      showSettings = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget page;

    if (showSettings) {
      page = SettingsScreen(
        onBack: closeSettings,
      );
    } else if (selectedIndex == 0) {
      page = DashboardScreen(
        onSettingsTap: openSettings,
        onWeatherTap: openWeather,
        onIrrigationTap: openIrrigation,
      );
    } else if (selectedIndex == 1) {
      page = const MonitoringScreen();
    } else if (selectedIndex == 2) {
      page = const WeatherScreen();
    } else if (selectedIndex == 3) {
      page = const IrrigationScreen();
    } else if (selectedIndex == 4) {
      page = const HistoryScreen();
    } else {
      page = const Center(
        child: Text('Halaman tidak ditemukan'),
      );
    }

    return Scaffold(
      body: page,
      bottomNavigationBar: showSettings
          ? null
          : NavigationBar(
              height: 68,
              selectedIndex: selectedIndex,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFECF3ED),
              onDestinationSelected: (index) {
                setState(() {
                  selectedIndex = index;
                  showSettings = false;
                });
              },
              destinations: [
                for (int i = 0; i < titles.length; i++)
                  NavigationDestination(
                    icon: Icon(icons[i]),
                    label: titles[i],
                  ),
              ],
            ),
    );
  }
}
