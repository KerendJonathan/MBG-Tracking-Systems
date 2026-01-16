import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/gps_log_model.dart';
import 'offline_storage_service.dart';
import 'firebase_service.dart';

class LocationService {
  final OfflineStorageService _offlineStorage;
  final FirebaseService _firebaseService;
  final Battery _battery = Battery();
  final Connectivity _connectivity = Connectivity();

  LocationService(this._offlineStorage, this._firebaseService);

  Future<Position> getCurrentPosition() async {
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  Future<int> getBatteryLevel() async {
    try {
      return await _battery.batteryLevel;
    } catch (e) {
      return 0;
    }
  }

  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }

  Future<void> syncOfflineLogs(String vehicleId) async {
    final isConnected = await isOnline();
    if (!isConnected) return;

    final logs = await _offlineStorage.getAllGPSLogs();
    
    for (final log in logs) {
      try {
        await _firebaseService.sendLocationUpdate(vehicleId, log);
        await _firebaseService.saveGPSLogHistory(log);
        await _offlineStorage.deleteGPSLog(log.id);
      } catch (e) {
        // Keep in offline storage if sync fails
        break;
      }
    }
  }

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
        await _firebaseService.sendLocationUpdate(vehicleId, gpsLog);
        await _firebaseService.saveGPSLogHistory(gpsLog);
        
        // Sync any pending offline logs
        await syncOfflineLogs(vehicleId);
      } catch (e) {
        // If online sync fails, save offline
        await _offlineStorage.saveGPSLog(gpsLog);
      }
    } else {
      // Save offline when no connection
      await _offlineStorage.saveGPSLog(gpsLog);
    }
  }
}
