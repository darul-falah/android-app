import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'models/prayer_time.dart';
import 'services/prayer_service.dart';
import 'services/time_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  late Timer _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  final IstTimeService _timeService = IstTimeService();
  final PrayerService _prayerService = PrayerService();
  
  late DateTime _currentTime;
  late Future<List<PrayerTime>> _prayerTimesFuture;
  List<PrayerTime> _prayerTimes = [];

  @override
  void initState() {
    super.initState();
    _currentTime = _timeService.now();
    _prayerTimesFuture = _loadPrayerTimes(_currentTime);
    _startTimer();
  }

  Future<List<PrayerTime>> _loadPrayerTimes(DateTime now) async {
    try {
      final times = await _prayerService.getPrayerTimes(now);
      if (mounted) {
        setState(() {
          _prayerTimes = times;
        });
      }
      return times;
    } catch (e) {
      debugPrint('Error loading prayer times: $e');
      return [];
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = _timeService.now();
      });
      if (_prayerTimes.isNotEmpty) {
        _checkAdhanTime();
      }
    });
  }

  void _checkAdhanTime() {
    String currentTimeString = DateFormat('H:mm').format(_currentTime);
    
    for (PrayerTime prayer in _prayerTimes) {
      if (currentTimeString == prayer.adhanTime) {
        _playAdhan(prayer.name);
        break;
      }
    }
  }

  Future<void> _playAdhan(String prayerName) async {
    try {
      String audioFile = prayerName == 'FAJR' ? 'audio/adhan_fajr.m4a' : 'audio/adhan.m4a';
      await _audioPlayer.play(AssetSource(audioFile));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Adhan Time - $prayerName'),
            backgroundColor: const Color(0xFFFFB566),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error playing adhan: $e');
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _openWebsite() async {
    final String urlString = 'https://darul-falah.github.io/mosque/index.html';
    final Uri url = Uri.parse(urlString);
    try {
      // Try multiple launch modes for better compatibility
      bool launched = false;
      
      // First try external application
      try {
        launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('External app launch failed: $e');
      }
      
      // If external failed, try in-app web view (works well on emulators)
      if (!launched) {
        try {
          launched = await launchUrl(
            url, 
            mode: LaunchMode.inAppWebView,
            webViewConfiguration: const WebViewConfiguration(
              enableJavaScript: true,
              enableDomStorage: true,
            ),
          );
        } catch (e) {
          debugPrint('In-app web view launch failed: $e');
        }
      }
      
      // Last resort: platform default
      if (!launched) {
        try {
          launched = await launchUrl(url, mode: LaunchMode.platformDefault);
        } catch (e) {
          debugPrint('Platform default launch failed: $e');
        }
      }
      
      if (launched) {
        _showSuccessMessage('Opening website...');
      } else {
        _showUrlFallback('Website URL', urlString);
      }
    } catch (e) {
      debugPrint('All launch attempts failed: $e');
      _showUrlFallback('Website URL', urlString);
    }
  }

  Future<void> _openDonations() async {
    final String urlString = 'https://darul-falah.github.io/mosque/donations.html';
    final Uri url = Uri.parse(urlString);
    try {
      // Try multiple launch modes for better compatibility
      bool launched = false;
      
      // First try external application
      try {
        launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('External app launch failed: $e');
      }
      
      // If external failed, try in-app web view (works well on emulators)
      if (!launched) {
        try {
          launched = await launchUrl(
            url, 
            mode: LaunchMode.inAppWebView,
            webViewConfiguration: const WebViewConfiguration(
              enableJavaScript: true,
              enableDomStorage: true,
            ),
          );
        } catch (e) {
          debugPrint('In-app web view launch failed: $e');
        }
      }
      
      // Last resort: platform default
      if (!launched) {
        try {
          launched = await launchUrl(url, mode: LaunchMode.platformDefault);
        } catch (e) {
          debugPrint('Platform default launch failed: $e');
        }
      }
      
      if (launched) {
        _showSuccessMessage('Opening donations page...');
      } else {
        _showUrlFallback('Donations URL', urlString);
      }
    } catch (e) {
      debugPrint('All launch attempts failed: $e');
      _showUrlFallback('Donations URL', urlString);
    }
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showUrlFallback(String title, String url) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title (copy this link):'),
              const SizedBox(height: 4),
              Text(
                url,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFFFFB566),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'DISMISS',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: FutureBuilder<List<PrayerTime>>(
          future: _prayerTimesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No prayer times available.'));
            }

            return PrayerTimesContent(
              currentTime: _currentTime,
              prayerTimes: snapshot.data!,
              onOpenWebsite: _openWebsite,
              onOpenDonations: _openDonations,
            );
          },
        ),
      ),
    );
  }
}

class PrayerTimesContent extends StatelessWidget {
  final DateTime currentTime;
  final List<PrayerTime> prayerTimes;
  final VoidCallback onOpenWebsite;
  final VoidCallback onOpenDonations;

  const PrayerTimesContent({
    super.key,
    required this.currentTime,
    required this.prayerTimes,
    required this.onOpenWebsite,
    required this.onOpenDonations,
  });

  @override
  Widget build(BuildContext context) {
    var nextPrayer = PrayerService.getNextPrayer(currentTime, prayerTimes);
    String nextPrayerName = nextPrayer.name;
    
    // On Fridays, if the next prayer is Dhuhr, we should highlight Jum'ah instead.
    if (currentTime.weekday == DateTime.friday && nextPrayerName == 'DHUHR') {
      nextPrayerName = 'JUM\'AH';
    }

    final timeToNextPrayer = PrayerService.getTimeToNextPrayer(currentTime, prayerTimes);
    final hours = timeToNextPrayer.inHours;
    final minutes = timeToNextPrayer.inMinutes % 60;
    final seconds = timeToNextPrayer.inSeconds % 60;
    final countdownText = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = constraints.maxHeight;
        final screenWidth = constraints.maxWidth;

        if (screenHeight <= 0 || screenWidth <= 0) {
          return const Center(child: CircularProgressIndicator());
        }

        const double designWidth = 375.0;
        final double scale = (screenWidth / designWidth).clamp(0.8, 1.2);
        
        final double smallFontSize = 12.0 * scale;
        final double mediumFontSize = 14.0 * scale;
        final double largeFontSize = 18.0 * scale;
        final double xLargeFontSize = 24.0 * scale;
        final double clockFontSize = 48.0 * scale;

        final double smallPadding = 4.0 * scale;
        final double mediumPadding = 8.0 * scale;
        final double largePadding = 16.0 * scale;
        
        return Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: mediumPadding),
              decoration: const BoxDecoration(color: Color(0xFFFFB566)),
              child: Center(
                child: Text('Prayer', style: TextStyle(fontSize: largeFontSize, fontWeight: FontWeight.w500, color: Colors.white)),
              ),
            ),
            SizedBox(height: mediumPadding),
            
            // Welcome Text
            Text('Welcome to Darul Falah, Vikhroli', style: TextStyle(fontSize: smallFontSize, color: Colors.black54, fontWeight: FontWeight.w300, letterSpacing: 0.2)),
            SizedBox(height: smallPadding),

            // Date
            Text(DateFormat('EEEE dd MMMM yyyy').format(currentTime), style: TextStyle(fontSize: mediumFontSize, color: Colors.black87, fontWeight: FontWeight.w400)),
            SizedBox(height: smallPadding),

            // Current Time
            Text(DateFormat('H:mm:ss').format(currentTime), style: TextStyle(fontSize: clockFontSize, fontWeight: FontWeight.w300, color: Colors.black87)),
            SizedBox(height: mediumPadding),
            
            // Prayer Times Header
            Container(
              margin: EdgeInsets.symmetric(horizontal: largePadding),
              padding: EdgeInsets.symmetric(vertical: mediumPadding, horizontal: mediumPadding),
              decoration: const BoxDecoration(
                color: Color(0xFFFFB566),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
              ),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text('PRAYER', style: TextStyle(fontSize: mediumFontSize, fontWeight: FontWeight.w600, color: Colors.white))),
                  Expanded(flex: 1, child: Text('ADHAN', textAlign: TextAlign.center, style: TextStyle(fontSize: mediumFontSize, fontWeight: FontWeight.w600, color: Colors.white))),
                  Expanded(flex: 1, child: Text('IQAMAH', textAlign: TextAlign.center, style: TextStyle(fontSize: mediumFontSize, fontWeight: FontWeight.w600, color: Colors.white))),
                ],
              ),
            ),

            // Prayer Times List
            Expanded(
              child: Container(
                margin: EdgeInsets.only(left: largePadding, right: largePadding, bottom: smallPadding),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: prayerTimes.map((prayer) {
                      bool isHighlighted = prayer.name == nextPrayerName;
                      
                      return buildPrayerTimeRow(
                        context,
                        prayer,
                        isHighlighted,
                        scale,
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            
            // Countdown Timer
            Container(
              margin: EdgeInsets.all(mediumPadding),
              padding: EdgeInsets.symmetric(vertical: mediumPadding, horizontal: mediumPadding),
              decoration: BoxDecoration(color: const Color(0xFFFFB566), borderRadius: BorderRadius.circular(8)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.access_time, color: Colors.white, size: xLargeFontSize),
                  SizedBox(width: mediumPadding),
                  Text(
                    '$nextPrayerName\n$countdownText',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: mediumFontSize, fontWeight: FontWeight.w500, color: Colors.white, height: 1.2),
                  ),
                ],
              ),
            ),

            // Bottom Navigation
            Container(
              height: 60 * scale,
              decoration: const BoxDecoration(
                color: Color(0xFFFFB566),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: onOpenWebsite,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.language, color: Colors.black, size: xLargeFontSize),
                        SizedBox(height: smallPadding),
                        Text('Website', style: TextStyle(color: Colors.black, fontSize: smallFontSize)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: onOpenDonations,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.volunteer_activism, color: Colors.black, size: xLargeFontSize),
                        SizedBox(height: smallPadding),
                        Text('Donate', style: TextStyle(color: Colors.black, fontSize: smallFontSize, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget buildPrayerTimeRow(BuildContext context, PrayerTime prayer, bool isHighlighted, double scale) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 1.5 * scale),
      padding: EdgeInsets.symmetric(vertical: 8 * scale, horizontal: 12 * scale),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFB566) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              prayer.name,
              style: TextStyle(
                fontSize: 14 * scale,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              prayer.adhanTime,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14 * scale,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              prayer.hasIqamah ? prayer.iqamahTime : '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14 * scale,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
