import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> requestLocationPermissions() async {
    PermissionStatus whenInUseStatus = await Permission.locationWhenInUse.status;

    if (whenInUseStatus.isDenied) {
      whenInUseStatus = await Permission.locationWhenInUse.request();
    }

    if (whenInUseStatus.isPermanentlyDenied) {
      return false;
    }

    if (!whenInUseStatus.isGranted) {
      return false;
    }

    PermissionStatus alwaysStatus = await Permission.locationAlways.status;

    if (alwaysStatus.isDenied) {
      alwaysStatus = await Permission.locationAlways.request();
    }

    return alwaysStatus.isGranted;
  }

  Future<bool> hasLocationPermissions() async {
    final whenInUse = await Permission.locationWhenInUse.isGranted;
    final always = await Permission.locationAlways.isGranted;
    return whenInUse && always;
  }

  Future<bool> requestNotificationPermission() async {
    PermissionStatus status = await Permission.notification.status;
    
    if (status.isDenied) {
      status = await Permission.notification.request();
    }

    return status.isGranted;
  }

  Future<bool> requestCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;
    
    if (status.isDenied) {
      status = await Permission.camera.request();
    }

    return status.isGranted;
  }

  Future<void> openAppSettings() async {
    await openAppSettings();
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Permission.location.serviceStatus.isEnabled;
  }
}
