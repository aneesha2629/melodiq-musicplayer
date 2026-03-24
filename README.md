# MelodIQ - Smart Music Player

A beautiful, modern music player built with Flutter featuring a sleek pink and blue gradient design.

## Features

🎵 **Music Playback**
- Play, pause, skip, and control your music
- Volume control and progress tracking
- Shuffle and repeat modes
- Real-time playback controls

📁 **File Management**
- Import music files from your device
- Support for MP3, M4A, WAV, FLAC, AAC, and OGG formats
- Automatic metadata extraction (title, artist, album, genre)
- Scan device for existing music files

🎨 **Beautiful UI**
- Modern Material 3 design
- Pink and blue gradient theme
- Responsive layout with sidebar navigation
- Animated components and smooth transitions

📱 **Smart Features**
- Create and manage custom playlists
- Like/unlike songs
- Recent songs tracking
- Search functionality with genre filtering
- Demo songs for preview

## Screenshots

*Add screenshots of your app here*

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/melodiq.git
   cd melodiq
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Building for Release

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

## Dependencies

### Core Dependencies
- `flutter` - Flutter SDK
- `provider` - State management
- `shared_preferences` - Local data storage

### Audio & File Handling
- `just_audio` - Audio playback
- `audio_session` - Audio session management
- `file_picker` - File selection
- `permission_handler` - Device permissions
- `path_provider` - File system paths
- `audiotags` - Audio metadata extraction

### UI & Design
- `google_fonts` - Custom fonts (Nunito, Outfit)
- `animated_text_kit` - Text animations
- `flutter_animate` - UI animations
- `percent_indicator` - Progress indicators

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── song.dart            # Song data model
│   └── playlist.dart        # Playlist data model
├── providers/
│   └── music_provider.dart  # State management
├── services/
│   └── audio_service.dart   # Audio & file services
├── screens/
│   └── home_screen.d ← Primary, nav
blueLight:  #4D8EFF   ← Secondary elements
```

---

## 🌐 Deploy to Web

After `flutter build web`:
- Upload `build/web/` to **Firebase Hosting**, **Netlify**, **Vercel**, or **GitHub Pages**

```bash
# Firebase example
firebase init hosting
firebase deploy
```
