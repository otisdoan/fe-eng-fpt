# 📱 Speaking Room Flutter App

Mobile app cho ứng dụng luyện nói tiếng Anh theo phòng (Room-based Speaking App).

## 📋 Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod
- **Routing**: go_router
- **Network**: Dio
- **Realtime**: Socket.IO Client
- **Voice**: Agora RTC Engine
- **Storage**: flutter_secure_storage + shared_preferences

## 🚀 Quick Start

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Update API Base URL

Edit `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_IP:3000';
```

**Important**:

- For iOS Simulator: Use `http://localhost:3000`
- For Android Emulator: Use `http://10.0.2.2:3000`
- For Real Device: Use your computer's IP address `http://192.168.x.x:3000`

### 3. Run the App

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Choose device
flutter run
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/         # App constants, API endpoints
│   ├── network/           # Dio client, API services
│   ├── storage/           # Storage services
│   ├── utils/             # Utility functions
│   └── providers/         # Core providers
├── features/
│   ├── auth/              # Authentication feature
│   │   ├── data/          # Data sources, repositories
│   │   ├── domain/        # Entities, use cases
│   │   └── presentation/  # UI, providers, state
│   ├── rooms/             # Room management feature
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── voice/             # Voice communication feature
│       ├── data/
│       ├── domain/
│       └── presentation/
├── shared/
│   ├── models/            # Shared data models
│   ├── widgets/           # Reusable widgets
│   └── providers/         # Shared providers
└── main.dart              # App entry point
```

## 🔧 Development

### Code Generation

For models with freezed/json_serializable:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Watch mode:

```bash
flutter pub run build_runner watch
```

### Linting

```bash
flutter analyze
```

### Testing

```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widgets

# Integration tests
flutter test integration_test
```

## 📱 Permissions

### Android

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### iOS

Add to `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone for voice communication</string>
<key>NSCameraUsageDescription</key>
<string>We need access to your camera (optional)</string>
```

## 🎤 Agora Setup

1. Create account at [Agora.io](https://www.agora.io/)
2. Create a project and get App ID
3. Update backend `.env` with Agora credentials
4. App will receive Agora token from backend API

## ✅ Completed Tasks

- [x] Task 1.2.1: Install Flutter dependencies
- [x] Task 1.2.2: Create project structure
- [x] Task 1.2.3: Setup Dio client for API calls
- [x] Task 1.2.4: Setup storage services
- [x] Task 1.2.5: Setup Riverpod providers
- [x] Task 1.2.6: Create constants and configuration
- [x] Test: Flutter analyze passed

## 🔜 Next Steps

- [ ] Task 3.2: Implement Authentication UI
- [ ] Task 4.2: Implement Room Management UI
- [ ] Task 5.2: Integrate Agora Voice SDK

## 📝 Notes

- Make sure backend server is running before testing the app
- Update API base URL according to your setup (localhost, emulator, real device)
- Request microphone permission before joining a room

---

Built with ❤️ using [Flutter](https://flutter.dev)
