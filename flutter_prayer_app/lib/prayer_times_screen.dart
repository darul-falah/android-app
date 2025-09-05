import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'models/prayer_time.dart';
import 'services/prayer_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  late Timer _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Current time and date
  DateTime _currentTime = DateTime.now();
  
  // Prayer times from service
  late List<PrayerTime> _prayerTimes;

  @override
  void initState() {
    super.initState();
    _prayerTimes = PrayerService.getPrayerTimes();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
      _checkAdhanTime();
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
      
      // Show simple notification via SnackBar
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

  Widget _buildPrayerTimeRow(PrayerTime prayer, bool isCurrentPrayer, double scale) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 1.5 * scale),
      padding: EdgeInsets.symmetric(vertical: 8 * scale, horizontal: 12 * scale),
      decoration: BoxDecoration(
        color: isCurrentPrayer ? const Color(0xFFFFB566) : Colors.white,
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
                fontWeight: isCurrentPrayer ? FontWeight.bold : FontWeight.w500,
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
                fontWeight: isCurrentPrayer ? FontWeight.bold : FontWeight.w500,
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
                fontWeight: isCurrentPrayer ? FontWeight.bold : FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentPrayerName() {
    final currentPrayer = PrayerService.getCurrentPrayer(_currentTime);
    return currentPrayer.name;
  }

  String _getCountdownText() {
    final timeToNext = PrayerService.getTimeToNextPrayer(_currentTime);
    final hours = timeToNext.inHours;
    final minutes = timeToNext.inMinutes % 60;
    final seconds = timeToNext.inSeconds % 60;
    
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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
    String currentPrayer = _getCurrentPrayerName();
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;
            final screenWidth = constraints.maxWidth;

            // Safety check for valid constraints
            if (screenHeight <= 0 || screenWidth <= 0) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // More robust scaling based on screen width
            const double designWidth = 375.0; // A standard phone width
            final double scale = (screenWidth / designWidth).clamp(0.8, 1.2);

            // Define font sizes and padding using the scale factor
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
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFB566),
                  ),
                  child: Center(
                    child: Text(
                      'Prayer',
                      style: TextStyle(
                        fontSize: largeFontSize,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: mediumPadding),
            
                // Welcome text
                Text(
                  'Welcome to Darul Falah, Vikhroli',
                  style: TextStyle(
                    fontSize: smallFontSize,
                    color: Colors.black54,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 0.2,
                  ),
                ),
                
                SizedBox(height: smallPadding),
                
                // Date
                Text(
                  DateFormat('EEEE dd MMMM yyyy').format(_currentTime),
                  style: TextStyle(
                    fontSize: mediumFontSize,
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                
                SizedBox(height: smallPadding),
                
                // Current time
                Text(
                  DateFormat('H:mm:ss').format(_currentTime),
                  style: TextStyle(
                    fontSize: clockFontSize,
                    fontWeight: FontWeight.w300,
                    color: Colors.black87,
                  ),
                ),
                
                SizedBox(height: mediumPadding),
                
                // Prayer times header
                Container(
                  margin: EdgeInsets.symmetric(horizontal: largePadding),
                  padding: EdgeInsets.symmetric(vertical: mediumPadding, horizontal: mediumPadding),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFB566),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'PRAYER',
                          style: TextStyle(
                            fontSize: mediumFontSize, 
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'ADHAN',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: mediumFontSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'IQAMAH',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: mediumFontSize,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            
                // Prayer times list
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      left: largePadding, 
                      right: largePadding, 
                      bottom: smallPadding
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _prayerTimes.map((prayer) {
                          bool isCurrentPrayer = prayer.name == currentPrayer;
                          return _buildPrayerTimeRow(prayer, isCurrentPrayer, scale);
                        }).toList(),
                      ),
                    ),
                  ),
                ),
            
                // Countdown timer
                Container(
                  margin: EdgeInsets.all(mediumPadding),
                  padding: EdgeInsets.symmetric(vertical: mediumPadding, horizontal: mediumPadding),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB566),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Colors.white,
                        size: xLargeFontSize,
                      ),
                      SizedBox(width: mediumPadding),
                      Text(
                        '${PrayerService.getNextPrayer(_currentTime).name}\n${_getCountdownText()}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: mediumFontSize,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
            
                // Bottom navigation bar
                Container(
                  height: 60 * scale,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFB566),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: _openWebsite,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.language, color: Colors.black, 
                              size: xLargeFontSize),
                            SizedBox(height: smallPadding),
                            Text('Website', style: TextStyle(color: Colors.black, 
                              fontSize: smallFontSize)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _openDonations,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.volunteer_activism, color: Colors.black, 
                              size: xLargeFontSize),
                              SizedBox(height: smallPadding),
                            Text('Donate', style: TextStyle(color: Colors.black, 
                              fontSize: smallFontSize, 
                              fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
