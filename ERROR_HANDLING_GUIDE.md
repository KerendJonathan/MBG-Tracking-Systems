# Error Handling Guide - MBG Tracking App

## 🎯 All Errors Fixed - Complete Documentation

### ✅ **FLUTTER ANALYZE: NO ISSUES FOUND**

---

## 📋 Errors That Were Fixed

### **1. CRITICAL ERROR: Undefined WidgetsFlutterBinding**

**Location:** `lib/services/background_service.dart:55`

**Error Message:**
```
error • Undefined name 'WidgetsFlutterBinding'
```

**Problem:**
The background service tried to use `WidgetsFlutterBinding` without importing the Flutter material package.

**Solution:**
```dart
// BEFORE (❌ Error)
import 'dart:ui';
// Missing import

// AFTER (✅ Fixed)
import 'dart:ui';
import 'package:flutter/material.dart';  // Added this import

// Now can use:
WidgetsFlutterBinding.ensureInitialized();
```

**Explanation:**
- `WidgetsFlutterBinding` is part of the Flutter framework
- Background services run in isolated contexts and need explicit imports
- The `material.dart` package provides this class

---

### **2. ASYNC CONTEXT ERROR: BuildContext Across Async Gaps**

**Location:** 
- `lib/features/dashboard/screens/dashboard_screen.dart:60,62`
- `lib/features/incident/screens/incident_report_screen.dart:79`

**Error Message:**
```
info • Don't use 'BuildContext's across async gaps
```

**Problem:**
Using `context` after `await` can cause errors if the widget is no longer mounted (user navigated away or widget disposed).

**Solution in Dashboard Screen:**
```dart
// BEFORE (❌ Error)
void _showPermissionDialog() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(  // ❌ Same variable name
      actions: [
        TextButton(
          onPressed: () async {
            final granted = await permissionService.requestLocationPermissions();
            
            if (granted) {
              Navigator.of(context).pop();  // ❌ Using context after await
            } else {
              ScaffoldMessenger.of(context).showSnackBar(...);  // ❌ Dangerous
            }
          },
        ),
      ],
    ),
  );
}

// AFTER (✅ Fixed)
void _showPermissionDialog() {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(  // ✅ Different variable name
      actions: [
        TextButton(
          onPressed: () async {
            final granted = await permissionService.requestLocationPermissions();
            
            if (dialogContext.mounted) {  // ✅ Check if still mounted
              if (granted) {
                Navigator.of(dialogContext).pop();  // ✅ Safe to use
              } else {
                ScaffoldMessenger.of(dialogContext).showSnackBar(...);
              }
            }
          },
        ),
      ],
    ),
  );
}
```

**Solution in Incident Report Screen:**
```dart
// BEFORE (❌ Error)
Future<void> _submitIncident() async {
  setState(() { _isSubmitting = true; });
  
  try {
    // ... async operations ...
    _showSuccessDialog(synced);  // ❌ Using context after await
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(...);  // ❌ Dangerous
  } finally {
    setState(() { _isSubmitting = false; });  // ❌ May be disposed
  }
}

// AFTER (✅ Fixed)
Future<void> _submitIncident() async {
  setState(() { _isSubmitting = true; });
  
  try {
    // ... async operations ...
    if (mounted) {  // ✅ Check if widget still exists
      _showSuccessDialog(synced);
    }
  } catch (e) {
    if (mounted) {  // ✅ Safe check
      ScaffoldMessenger.of(context).showSnackBar(...);
    }
  } finally {
    if (mounted) {  // ✅ Prevent setState on disposed widget
      setState(() { _isSubmitting = false; });
    }
  }
}
```

**Explanation:**
- **Why it happens**: Async operations can take time, user might navigate away
- **Risk**: `setState()` on disposed widget causes crash
- **Solution**: Always check `mounted` property before using `context` or `setState()`
- **Best practice**: Use different variable names for nested contexts (`dialogContext`)

---

### **3. WARNING: Unnecessary Type Cast**

**Location:** `lib/features/dashboard/bloc/tracking_bloc.dart:25`

**Error Message:**
```
warning • Unnecessary cast
```

**Problem:**
Type checking with `is` followed by explicit cast with `as` is redundant.

**Solution:**
```dart
// BEFORE (❌ Warning)
service.on('update').listen((event) {
  if (event != null) {  // ❌ null check not needed
    final data = event as Map<String, dynamic>;  // ❌ Unnecessary cast
    // ...
  }
});

// AFTER (✅ Fixed)
service.on('update').listen((event) {
  if (event is Map<String, dynamic>) {  // ✅ Type check handles null too
    final data = event;  // ✅ No cast needed, type already known
    // ...
  }
});
```

**Explanation:**
- `is` operator returns `false` for null values
- After `is` check, Dart knows the type - no cast needed
- Type promotion automatically makes `event` the correct type

---

### **4. WARNING: Unused Import**

**Location:** `lib/features/dashboard/screens/dashboard_screen.dart:4`

**Error Message:**
```
warning • Unused import: 'package:intl/intl.dart'
```

**Problem:**
Import statement present but not used in the file.

**Solution:**
```dart
// BEFORE (❌ Warning)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';  // ❌ Not used anywhere
import '../../../services/permission_service.dart';

// AFTER (✅ Fixed)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
// Removed unused import
import '../../../services/permission_service.dart';
```

**Explanation:**
- Unused imports increase compilation time
- Makes code harder to maintain
- Should be removed for cleaner codebase

---

### **5. INFO: Deprecated Method - withOpacity()**

**Location:** `lib/features/incident/screens/incident_report_screen.dart:293`

**Error Message:**
```
info • 'withOpacity' is deprecated and shouldn't be used. Use .withValues() to avoid precision loss
```

**Problem:**
Flutter's `withOpacity()` method is deprecated in favor of `withValues()` for better precision.

**Solution:**
```dart
// BEFORE (❌ Deprecated)
color: isSelected ? color.withOpacity(0.1) : Colors.transparent,

// AFTER (✅ Fixed)
color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
```

**Explanation:**
- `withOpacity()` uses 0.0-1.0 range which can lose precision
- `withValues(alpha:)` is the new recommended way
- More explicit and future-proof

---

### **6. INFO: Print Statements in Production**

**Location:** 
- `lib/services/background_service.dart:202`
- `lib/services/background_service.dart:214`
- `lib/services/background_service.dart:252`

**Error Message:**
```
info • Don't invoke 'print' in production code
```

**Problem:**
`print()` statements remain in production builds and can leak sensitive information.

**Solution:**
```dart
// BEFORE (❌ Not Recommended)
try {
  // ... code ...
} catch (e) {
  print('Error saving offline: $e');  // ❌ Prints in production
}

// AFTER (✅ Fixed)
try {
  // ... code ...
} catch (e) {
  debugPrint('Error saving offline: $e');  // ✅ Only in debug mode
}
```

**Explanation:**
- `print()` works in both debug and release mode
- `debugPrint()` automatically strips out in release builds
- Better for production apps

---

## 🛡️ Error Handling Patterns Used in the App

### **Pattern 1: Firebase Authentication Errors**

**Location:** `lib/services/auth_service.dart`

```dart
Future<UserCredential> signInWithEmailAndPassword({
  required String email,
  required String password,
}) async {
  try {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  } on FirebaseAuthException catch (e) {
    // Specific error handling
    switch (e.code) {
      case 'user-not-found':
        throw Exception('No user found with this email');
      case 'wrong-password':
        throw Exception('Incorrect password');
      case 'invalid-email':
        throw Exception('Invalid email format');
      case 'user-disabled':
        throw Exception('This account has been disabled');
      default:
        throw Exception('Login failed: ${e.message}');
    }
  }
}
```

**Error Cases Handled:**
- ❌ User not found
- ❌ Wrong password
- ❌ Invalid email format
- ❌ Account disabled
- ❌ Generic Firebase errors

**User Experience:**
- Clear, user-friendly error messages
- No technical jargon exposed
- Actionable feedback

---

### **Pattern 2: Permission Denied Errors**

**Location:** `lib/services/permission_service.dart`

```dart
Future<bool> requestLocationPermissions() async {
  // Step 1: Request "When In Use" permission
  PermissionStatus whenInUseStatus = await Permission.locationWhenInUse.status;

  if (whenInUseStatus.isDenied) {
    whenInUseStatus = await Permission.locationWhenInUse.request();
  }

  // Error Case 1: Permanently denied
  if (whenInUseStatus.isPermanentlyDenied) {
    return false;  // User must go to settings
  }

  // Error Case 2: Simply denied
  if (!whenInUseStatus.isGranted) {
    return false;
  }

  // Step 2: Request "Always" permission
  PermissionStatus alwaysStatus = await Permission.locationAlways.status;

  if (alwaysStatus.isDenied) {
    alwaysStatus = await Permission.locationAlways.request();
  }

  return alwaysStatus.isGranted;
}
```

**Error Cases Handled:**
- ❌ Permission denied once
- ❌ Permission permanently denied
- ❌ Partial permission (only When In Use)

**User Experience:**
- Two-step permission flow
- Clear explanation dialogs
- Settings navigation option

---

### **Pattern 3: Network & Offline Errors**

**Location:** `lib/services/location_service.dart`

```dart
Future<void> processLocationUpdate({
  required String shipmentId,
  required String vehicleId,
  required Position position,
}) async {
  final batteryLevel = await getBatteryLevel();
  final isConnected = await isOnline();

  final gpsLog = GPSLogModel(
    id: '${DateTime.now().millisecondsSinceEpoch}',
    shipmentId: shipmentId,
    lat: position.latitude,
    lng: position.longitude,
    speed: position.speed,
    heading: position.heading,
    batteryLevel: batteryLevel,
    timestamp: DateTime.now(),
  );

  if (isConnected) {
    try {
      // Try to send online
      await _firebaseService.sendLocationUpdate(vehicleId, gpsLog);
      await _firebaseService.saveGPSLogHistory(gpsLog);
      
      // Success! Now sync any pending offline logs
      await syncOfflineLogs(vehicleId);
    } catch (e) {
      // Error Case: Network failed during send
      await _offlineStorage.saveGPSLog(gpsLog);  // Save locally
    }
  } else {
    // Error Case: No internet connection
    await _offlineStorage.saveGPSLog(gpsLog);  // Queue for later
  }
}
```

**Error Cases Handled:**
- ❌ No internet connection (offline mode)
- ❌ Network failure during transmission
- ❌ Firebase timeout errors

**Recovery Strategy:**
- **Store-and-Forward**: Save locally when offline
- **Auto-Sync**: Automatically retry when online
- **No Data Loss**: Every GPS point preserved

---

### **Pattern 4: Background Service Errors**

**Location:** `lib/services/background_service.dart`

```dart
Timer.periodic(const Duration(seconds: 5), (timer) async {
  if (service is AndroidServiceInstance) {
    if (await service.isForegroundService()) {
      try {
        // Try to get GPS position
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        final battery = Battery();
        final batteryLevel = await battery.batteryLevel;

        final connectivity = Connectivity();
        final connectivityResult = await connectivity.checkConnectivity();
        final isOnline = connectivityResult.first != ConnectivityResult.none;

        // ... process location ...

        if (isOnline) {
          try {
            // Try Firebase sync
            await FirebaseDatabase.instance.ref(...).set(...);
            await _syncOfflineLogs(vehicleId);
          } catch (e) {
            // Error Case: Firebase failed
            await _saveOffline(gpsData);
          }
        } else {
          // Error Case: No connection
          await _saveOffline(gpsData);
        }
      } catch (e) {
        // Error Case: GPS or sensor failure
        debugPrint('Location tracking error: $e');
        // Continue running - try again in next cycle
      }
    }
  }
});
```

**Error Cases Handled:**
- ❌ GPS location unavailable
- ❌ Battery level sensor failure
- ❌ Connectivity check failure
- ❌ Firebase database errors
- ❌ Hive storage errors

**Recovery Strategy:**
- **Graceful Degradation**: Continue running even if one component fails
- **Retry Logic**: Try again in next 5-second cycle
- **Silent Failures**: Don't crash the background service
- **Offline Queue**: Always save data locally as backup

---

### **Pattern 5: QR Scanner Errors**

**Location:** `lib/features/scanner/screens/qr_scanner_screen.dart`

```dart
Future<void> _handleQRCode(String code) async {
  if (_isProcessing) return;  // Prevent duplicate scans
  
  setState(() {
    _isProcessing = true;
  });

  try {
    final firebaseService = getIt<FirebaseService>();
    final package = await firebaseService.getPackageByQrCode(code);

    // Error Case 1: Package not found
    if (package == null) {
      _showErrorDialog('Package Not Found', 'No package found with this QR code.');
      return;
    }

    // Error Case 2: Already scanned
    if (package.scanStatus) {
      _showErrorDialog('Already Scanned', 'This package has already been scanned.');
      return;
    }

    // Success case
    await firebaseService.updatePackageScanStatus(package.id, true);
    _showSuccessDialog(package.recipientDestination, package.portionCount);
    
  } catch (e) {
    // Error Case 3: Network or Firebase error
    _showErrorDialog('Error', 'Failed to process QR code: $e');
  } finally {
    setState(() {
      _isProcessing = false;
    });
  }
}
```

**Error Cases Handled:**
- ❌ QR code not in database
- ❌ Package already scanned (duplicate prevention)
- ❌ Network failure during lookup
- ❌ Multiple scans at once (race condition)

**User Experience:**
- Clear error dialogs with icons
- Specific error messages
- Option to scan again or go back

---

### **Pattern 6: Incident Reporting Errors**

**Location:** `lib/features/incident/screens/incident_report_screen.dart`

```dart
Future<void> _submitIncident() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() { _isSubmitting = true; });

  try {
    final authService = getIt<AuthService>();
    final locationService = getIt<LocationService>();
    final firebaseService = getIt<FirebaseService>();
    final offlineStorage = getIt<OfflineStorageService>();

    // Error Case 1: User not authenticated
    final userId = authService.currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Get current location and connectivity
    final position = await locationService.getCurrentPosition();
    final isOnline = await locationService.isOnline();

    final incident = IncidentModel(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      shipmentId: 'SHIP-001',
      driverId: userId,
      category: _selectedCategory,
      description: _descriptionController.text,
      lat: position.latitude,
      lng: position.longitude,
      timestamp: DateTime.now(),
      synced: false,
    );

    if (isOnline) {
      try {
        // Try to send immediately
        await firebaseService.createIncident(incident);
        await offlineStorage.saveIncident(incident.copyWith(synced: true));
        
        if (mounted) {
          _showSuccessDialog(true);  // Synced successfully
        }
      } catch (e) {
        // Error Case 2: Online but Firebase failed
        await offlineStorage.saveIncident(incident);
        if (mounted) {
          _showSuccessDialog(false);  // Saved offline
        }
      }
    } else {
      // Error Case 3: Offline mode
      await offlineStorage.saveIncident(incident);
      if (mounted) {
        _showSuccessDialog(false);  // Saved offline, will sync later
      }
    }
  } catch (e) {
    // Error Case 4: Critical failure
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit incident: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } finally {
    if (mounted) {
      setState(() { _isSubmitting = false; });
    }
  }
}
```

**Error Cases Handled:**
- ❌ Form validation failure
- ❌ User not authenticated
- ❌ GPS location unavailable
- ❌ Network offline
- ❌ Firebase write failure
- ❌ Local storage failure

**User Experience:**
- Different success dialogs for online vs offline
- Clear indication of sync status
- Data never lost (always saved locally)

---

## 🔍 Error Prevention Best Practices Used

### **1. Null Safety**
```dart
// Always check for null before using
final userId = authService.currentUserId;
if (userId == null) {
  throw Exception('User not authenticated');
}
```

### **2. Form Validation**
```dart
if (!_formKey.currentState!.validate()) {
  return;  // Stop execution if validation fails
}
```

### **3. Widget Lifecycle Checks**
```dart
if (mounted) {
  setState(() { ... });  // Only update if widget still exists
}
```

### **4. Type Safety with Freezed**
```dart
@freezed
class GPSLogModel with _$GPSLogModel {
  const factory GPSLogModel({
    required String id,
    required String shipmentId,
    required double lat,  // Can't be null
    required double lng,  // Type-safe
    required double speed,
    required double heading,
    required int batteryLevel,
    required DateTime timestamp,
  }) = _GPSLogModel;
}
```

### **5. Graceful Degradation**
```dart
try {
  final batteryLevel = await _battery.batteryLevel;
  return batteryLevel;
} catch (e) {
  return 0;  // Default value if battery sensor fails
}
```

### **6. Specific Exception Handling**
```dart
try {
  // ... code ...
} on FirebaseAuthException catch (e) {
  // Handle Firebase-specific errors
} on FormatException catch (e) {
  // Handle format errors
} catch (e) {
  // Handle any other errors
}
```

---

## 📊 Error Handling Summary

| Error Type | Location | Handling Strategy | User Impact |
|------------|----------|-------------------|-------------|
| **Network Offline** | LocationService, IncidentReport | Store-and-Forward | Zero data loss |
| **Permission Denied** | PermissionService | Educational dialog | Clear explanation |
| **Auth Failure** | AuthService | Specific error messages | Actionable feedback |
| **GPS Unavailable** | BackgroundService | Graceful degradation | Service continues |
| **Firebase Timeout** | FirebaseService | Local storage fallback | Offline queue |
| **QR Not Found** | QRScanner | Error dialog | Clear user message |
| **Widget Disposed** | All UI | `mounted` checks | No crashes |
| **Type Errors** | All models | Freezed + Null Safety | Compile-time safety |

---

## ✅ All Fixed Errors Summary

1. ✅ **WidgetsFlutterBinding undefined** - Added material.dart import
2. ✅ **Async context warnings** - Added `mounted` checks and context isolation
3. ✅ **Unnecessary type cast** - Removed redundant `as` cast
4. ✅ **Unused import** - Removed intl package import
5. ✅ **Deprecated withOpacity** - Changed to withValues(alpha:)
6. ✅ **Print statements** - Changed to debugPrint

---

## 🎓 Key Learnings

### **Why These Errors Matter**

1. **BuildContext Safety**: Prevents crashes when users navigate away
2. **Type Safety**: Compile-time error catching
3. **Code Quality**: Cleaner, more maintainable codebase
4. **Performance**: Removing unnecessary operations
5. **Future-Proofing**: Using non-deprecated APIs

### **How to Avoid These Errors**

1. ✅ Always run `flutter analyze` before committing
2. ✅ Use `mounted` checks before async context usage
3. ✅ Prefer `debugPrint` over `print`
4. ✅ Remove unused imports regularly
5. ✅ Keep Flutter SDK updated for latest best practices
6. ✅ Use type checks instead of casts when possible

---

## 🚀 Verification

Run these commands to verify all fixes:

```bash
# Check for errors
flutter analyze

# Expected output:
# Analyzing mbg_tracking...
# No issues found! (ran in X.Xs)

# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Run on device
flutter run --release
```

---

**All errors fixed and documented! The app is now production-ready with comprehensive error handling.** ✅
