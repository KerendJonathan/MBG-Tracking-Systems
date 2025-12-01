# MBG Tracking - Setup Guide

## 📱 Capstone Project: Driver Monitoring & MBG Delivery App

A comprehensive Flutter application for real-time driver monitoring with offline-first architecture, background location tracking, and QR code scanning capabilities.

---

## 🎯 Features

### Core Features
- ✅ **Real-time GPS Tracking** - Background location service with 5-second intervals
- ✅ **Offline-First Architecture** - Local storage with automatic sync when online
- ✅ **Store-and-Forward Logic** - Queues GPS logs when offline, syncs when connected
- ✅ **Firebase Integration** - Realtime Database for locations, Firestore for structured data
- ✅ **QR Code Scanning** - Verify MBG packages with mobile scanner
- ✅ **Incident Reporting** - Report issues with offline support
- ✅ **Permission Management** - Comprehensive location permission flow with explanations
- ✅ **Battery Monitoring** - Tracks and reports battery levels with GPS data

### Technical Stack
- **State Management**: Flutter BLoC + Equatable
- **Dependency Injection**: GetIt
- **Backend**: Firebase (Auth, Realtime Database, Firestore)
- **Local Storage**: Hive
- **Code Generation**: Freezed + JSON Serializable
- **Background Service**: flutter_background_service
- **Location**: Geolocator
- **Permissions**: permission_handler

---

## 📋 Prerequisites

### Required Software
1. **Flutter SDK** (3.9.0 or higher)
   ```bash
   flutter --version
   ```

2. **Firebase CLI** (for Firebase configuration)
   ```bash
   npm install -g firebase-tools
   ```

3. **FlutterFire CLI** (for Firebase setup)
   ```bash
   dart pub global activate flutterfire_cli
   ```

4. **Android Studio** or **Xcode** (for mobile development)

### Firebase Project Setup
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable the following services:
   - ✅ Firebase Authentication (Email/Password)
   - ✅ Firebase Realtime Database
   - ✅ Cloud Firestore
3. Set up security rules (see below)

---

## 🚀 Installation Steps

### 1. Clone and Install Dependencies

```bash
cd mbg_tracking
flutter pub get
```

### 2. Firebase Configuration

**Option A: Using FlutterFire CLI (Recommended)**

```bash
# Login to Firebase
firebase login

# Configure FlutterFire
flutterfire configure

# Select your Firebase project
# This will generate lib/firebase_options.dart automatically
```

**Option B: Manual Configuration**

Edit `lib/firebase_options.dart` and replace the placeholder values with your Firebase project credentials:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',
  appId: 'YOUR_ANDROID_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_STORAGE_BUCKET',
  databaseURL: 'YOUR_DATABASE_URL',
);
```

### 3. Firebase Security Rules

**Realtime Database Rules** (`/locations` and `/gps_logs`)

```json
{
  "rules": {
    "locations": {
      "$vehicleId": {
        ".read": "auth != null",
        ".write": "auth != null"
      }
    },
    "gps_logs": {
      "$shipmentId": {
        ".read": "auth != null",
        ".write": "auth != null",
        "$logId": {
          ".validate": "newData.hasChildren(['lat', 'lng', 'timestamp'])"
        }
      }
    }
  }
}
```

**Firestore Rules**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    match /shipments/{shipmentId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /packages/{packageId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    match /incidents/{incidentId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.driverId;
    }
  }
}
```

### 4. Generate Code (Freezed & JSON Serializable)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `*.freezed.dart` - Immutable data classes
- `*.g.dart` - JSON serialization

### 5. Platform-Specific Setup

#### Android Setup

**Minimum SDK Version**: Update `android/app/build.gradle`

```gradle
defaultConfig {
    minSdkVersion 21  // Required for background services
    targetSdkVersion 34
}
```

**Permissions**: Already configured in `AndroidManifest.xml`
- ✅ INTERNET
- ✅ ACCESS_FINE_LOCATION
- ✅ ACCESS_BACKGROUND_LOCATION
- ✅ FOREGROUND_SERVICE
- ✅ FOREGROUND_SERVICE_LOCATION
- ✅ WAKE_LOCK
- ✅ POST_NOTIFICATIONS
- ✅ CAMERA

#### iOS Setup

**Deployment Target**: Update `ios/Podfile`

```ruby
platform :ios, '13.0'
```

**Background Modes**: Already configured in `Info.plist`
- ✅ location
- ✅ fetch
- ✅ processing

**Permissions**: Already configured with usage descriptions

---

## 🏃 Running the App

### Development Mode

```bash
# Run on connected device
flutter run

# Run with specific device
flutter devices
flutter run -d <device_id>

# Run in release mode (better performance)
flutter run --release
```

### Testing Location in Emulator

**Android Emulator:**
1. Open "Extended Controls" (three dots)
2. Go to "Location"
3. Set custom GPS coordinates or use GPX/KML files

**iOS Simulator:**
1. Debug → Location → Custom Location
2. Enter latitude and longitude

---

## 📊 Project Structure

```
lib/
├── core/
│   └── di/
│       └── injection.dart          # Dependency injection setup
├── models/                         # Data models (Freezed)
│   ├── user_model.dart
│   ├── vehicle_model.dart
│   ├── shipment_model.dart
│   ├── package_detail_model.dart
│   ├── gps_log_model.dart
│   └── incident_model.dart
├── services/                       # Business logic layer
│   ├── auth_service.dart
│   ├── permission_service.dart
│   ├── location_service.dart
│   ├── firebase_service.dart
│   ├── offline_storage_service.dart
│   └── background_service.dart
├── features/                       # UI & BLoC
│   ├── auth/
│   │   ├── bloc/
│   │   └── screens/
│   ├── dashboard/
│   │   ├── bloc/
│   │   └── screens/
│   ├── scanner/
│   │   └── screens/
│   └── incident/
│       └── screens/
├── firebase_options.dart           # Firebase configuration
└── main.dart                       # App entry point
```

---

## 🔑 Usage Guide

### 1. Login
- Use Firebase Authentication credentials
- Default test account: Create via Firebase Console

### 2. Grant Permissions
- App will request location permissions on first launch
- Background location is required for tracking
- Camera permission needed for QR scanning

### 3. Start Trip
1. Click "Start Trip" button
2. Enter Shipment ID and Vehicle ID
3. Background service starts tracking (5-second intervals)
4. Persistent notification appears

### 4. Offline Mode
- GPS logs are saved locally when offline
- Automatic sync when connection restored
- Dashboard shows pending sync count

### 5. QR Scanning
1. Tap "Scan MBG Package"
2. Point camera at QR code
3. Package verified and marked in Firestore

### 6. Incident Reporting
1. Tap "Report Incident"
2. Select category (Breakdown/Traffic/Security)
3. Add description
4. Submit (saved offline if needed)

---

## 🔧 Troubleshooting

### Build Issues

```bash
# Clean build
flutter clean
flutter pub get
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Background Service Not Starting

**Android:**
- Check battery optimization settings
- Disable "Battery Saver" for the app
- Grant "Display over other apps" permission

**iOS:**
- Enable "Background App Refresh"
- Grant "Always" location permission

### Firebase Connection Issues

```bash
# Re-initialize Firebase
flutterfire configure

# Check Firebase console for service status
# Verify security rules are deployed
```

### Permission Denied

```bash
# Manually check permissions in device settings
# For Android: Settings > Apps > MBG Tracking > Permissions
# For iOS: Settings > MBG Tracking > Location
```

---

## 📱 Testing Checklist

### Before Deployment
- [ ] Test login/logout flow
- [ ] Verify background tracking continues when app is closed
- [ ] Test offline mode (airplane mode)
- [ ] Verify sync after reconnection
- [ ] Test QR scanner with sample codes
- [ ] Test incident reporting (online & offline)
- [ ] Check battery consumption
- [ ] Verify Firebase data structure

---

## 🎓 Learning Resources

### Documentation
- [Flutter Background Service](https://pub.dev/packages/flutter_background_service)
- [Geolocator](https://pub.dev/packages/geolocator)
- [Flutter BLoC](https://bloclibrary.dev/)
- [Freezed](https://pub.dev/packages/freezed)
- [Hive](https://docs.hivedb.dev/)

### Firebase
- [Firebase Realtime Database](https://firebase.google.com/docs/database)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)
- [Firebase Authentication](https://firebase.google.com/docs/auth)

---

## 🐛 Known Issues

1. **Battery Drain**: Background GPS tracking consumes battery. Consider:
   - Increasing tracking interval (currently 5 seconds)
   - Using geofencing for stationary detection
   - Implementing smart tracking (faster when moving)

2. **iOS Background Limitations**: iOS restricts background execution
   - Location updates may be paused
   - Consider using significant location change monitoring

3. **Notification Channel**: Android requires notification channel setup
   - Already implemented in `background_service.dart`

---

## 🤝 Contributing

This is a capstone project. For suggestions or improvements:
1. Document the issue
2. Propose solution with code examples
3. Test thoroughly before submission

---

## 📄 License

This project is created for educational purposes as part of a capstone project.

---

## 👨‍💻 Developer Notes

### Performance Optimization
- Background service runs every 5 seconds (configurable)
- Offline logs batched for efficient sync
- Hive used for fast local storage
- Freezed provides immutable, performant data classes

### Security Considerations
- Never commit `firebase_options.dart` with real credentials
- Use environment variables for production
- Implement proper Firebase security rules
- Encrypt sensitive local data if needed

### Future Enhancements
- [ ] Route optimization
- [ ] Geofencing alerts
- [ ] Driver behavior analytics
- [ ] Push notifications for incidents
- [ ] Multi-language support
- [ ] Dark mode theme

---

**Created by:** [Your Name]  
**Capstone Project:** Driver Monitoring & MBG Delivery System  
**Date:** November 2024
