# Prayer Times Flutter App

A simple Flutter application that displays Islamic prayer times with adhan audio playback, designed to replicate the exact UI from the ICCI Islamic Cultural Centre app.

## Features

- **Exact UI Replica**: Matches the design and layout of the original app screen
- **Real-time Clock**: Displays current time with live updates
- **Prayer Times Display**: Shows Adhan and Iqamah times for all five daily prayers plus Sunrise
- **Audio Playback**: Automatically plays adhan audio at prayer times
- **Countdown Timer**: Shows time remaining until next prayer
- **Current Prayer Highlighting**: Highlights the current prayer time in orange

## Prayer Times Displayed

- **Fajr**: 5:41 (Adhan) / 6:21 (Iqamah)
- **Sunrise**: 7:21
- **Dhuhr**: 12:40 (Adhan) / 12:50 (Iqamah)
- **Asr**: 15:19 (Adhan) / 15:29 (Iqamah)
- **Maghrib**: 17:56 (Adhan) / 18:06 (Iqamah) - *Currently highlighted*
- **Isha**: 19:30 (Adhan) / 19:45 (Iqamah)

## Technology Stack

- **Flutter**: Cross-platform mobile development framework
- **Dart**: Programming language
- **Poetry**: Python dependency management (for development environment)
- **audioplayers**: Flutter plugin for audio playback
- **intl**: Internationalization and date/time formatting

## Audio Files

The app includes authentic adhan audio files:
- `assets/audio/adhan.m4a` - General adhan for all prayers except Fajr
- `assets/audio/adhan_fajr.m4a` - Special adhan for Fajr prayer

## Project Structure

```
lib/
├── main.dart                 # Main application entry point
├── prayer_times_screen.dart  # Main UI screen
├── models/
│   └── prayer_time.dart     # Prayer time data model
└── services/
    └── prayer_service.dart  # Prayer time calculations and logic
```

## Setup Instructions

### Prerequisites
1. Flutter SDK installed
2. Poetry installed (for development environment management)
3. Android Studio or VS Code with Flutter extensions

### Installation

1. **Clone or setup the project:**
   ```bash
   cd flutter_prayer_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

### Poetry Environment (Optional)

This project uses Poetry for dependency management:

```bash
# Install dependencies
poetry install

# Run Flutter commands through Poetry
poetry run flutter run
poetry run flutter build apk
```

## Features in Detail

### Real-time Updates
- Clock updates every second
- Automatic detection of current prayer time
- Live countdown to next prayer

### Audio Playback
- Plays adhan automatically at prayer times
- Different audio for Fajr prayer
- Uses device's media volume

### UI Components
- Orange header matching original design (#FFB566)
- Prayer times table with headers
- Highlighted current prayer row
- Bottom navigation bar replica
- Real-time countdown display

## Customization

To modify prayer times, edit the `PrayerService.getPrayerTimes()` method in `lib/services/prayer_service.dart`.

To change colors, modify the color constants in the theme and screen files.

## Permissions

The app requires the following Android permissions:
- `INTERNET` - For potential future features
- `WAKE_LOCK` - To keep screen awake during adhan
- `FOREGROUND_SERVICE` - For background audio playback
- `RECEIVE_BOOT_COMPLETED` - For notifications after device restart
- `VIBRATE` - For prayer time notifications
- `SCHEDULE_EXACT_ALARM` - For precise prayer time scheduling

## Notes

- Prayer times are currently static and match the original app screenshot
- The app is designed for portrait orientation
- Islamic date is currently static (15 Sha'aban 1445)
- Time format is 24-hour

## License

This project is for educational purposes, replicating the UI design of the ICCI Islamic Cultural Centre app.
