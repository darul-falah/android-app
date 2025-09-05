import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'prayer_times_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrayerApp());
}

class PrayerApp extends StatelessWidget {
  const PrayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Prayer Times',
      theme: ThemeData(
        primaryColor: const Color(0xFFFFB566), // Orange color from the app
        scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Light grey background
        fontFamily: 'Roboto',
      ),
      home: const PrayerTimesScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
