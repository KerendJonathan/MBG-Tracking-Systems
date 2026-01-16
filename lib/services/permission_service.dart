
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

@lazySingleton
class PermissionService {
  /// Checks if location and background location permissions are granted.
  Future<bool> hasLocationPermissions() async {
    final status = await Permission.location.status;
    final backgroundStatus = await Permission.locationAlways.status;
    return status.isGranted && backgroundStatus.isGranted;
  }

  /// Requests location permissions from the user.
  ///
  /// This will first request [Permission.location]. If granted, it will
  /// then request [Permission.locationAlways] for background tracking.
  Future<bool> requestLocationPermissions() async {
    // Request foreground location permission
    final locationStatus = await Permission.location.request();

    if (locationStatus.isGranted) {
      // If foreground is granted, request background location permission
      final backgroundStatus = await Permission.locationAlways.request();
      return backgroundStatus.isGranted;
    }

    // Return false if foreground permission was not granted
    return false;
  }

   /// Opens the app settings for the user to manually enable permissions.
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
