
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../firebase_options.dart';

// --- Background Service Integration ---

Future<void> initializeTrackingService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStartService,
      autoStart: false,
      isForegroundMode: true,
      foregroundServiceNotificationId: 888,
      initialNotificationTitle: 'MBG Tracking Service',
      initialNotificationContent: 'Waiting for trip to start...',
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStartService,
    ),
  );
}

@pragma('vm:entry-point')
void onStartService(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Tracker? currentTracker;

  service.on('start').listen((event) async {
    final shipmentId = event?['shipmentId'] as String?;
    final vehicleId = event?['vehicleId'] as String?;
    final driverId = event?['driverId'] as String?;

    if (shipmentId == null || vehicleId == null || driverId == null) {
      return;
    }

    await currentTracker?.stop();
    currentTracker = Tracker(shipmentId, vehicleId, driverId, service);
    await currentTracker!.start();
  });

  service.on('stop').listen((event) async {
    await currentTracker?.stop();
    currentTracker = null;
    service.stopSelf();
  });
}

// --- Core Tracking Logic ---

class Tracker {
  final String shipmentId;
  final String vehicleId;
  final String driverId;
  final ServiceInstance service;

  final _db = FirebaseDatabase.instance.ref();
  final _battery = Battery();
  final _connectivity = Connectivity();

  StreamSubscription<Position>? _positionSubscription;
  Timer? _periodicSender;

  Position? _lastPosition;

  Tracker(this.shipmentId, this.vehicleId, this.driverId, this.service);

  Future<void> start() async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) return;

    // Immediately set presence to online
    await _db.child('presence/$vehicleId').set({'online': true, 'ts': ServerValue.timestamp});

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 10, // Update if position changes by 10 meters
      ),
    ).listen((position) {
      _lastPosition = position; // Always keep the latest position
    }, onError: (error) => debugPrint('[TRACKER] Stream Error: $error'));

    // Send data to DB every 15 seconds, regardless of position change
    _periodicSender = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (_lastPosition != null) {
        _processAndSendData(_lastPosition!);
      }
    });
  }

  Future<void> stop() async {
    _periodicSender?.cancel();
    await _positionSubscription?.cancel();
    
    // Set presence to offline with last known timestamp
    await _db.child('presence/$vehicleId/online').set(false);
    await _db.child('locations/$vehicleId/status').set('OFFLINE');

    _positionSubscription = null;
    _periodicSender = null;
  }

  Future<void> _processAndSendData(Position pos) async {
    try {
      final now = DateTime.now();
      final batteryLevel = await _battery.batteryLevel;
      final connectivityResult = await _connectivity.checkConnectivity();
      final isOnline = !connectivityResult.contains(ConnectivityResult.none);

      // 1. Send live data to the UI
      service.invoke('update', {
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'speed_ms': pos.speed,
        'battery_level': batteryLevel,
        'is_online': isOnline,
      });

      // 2. Prepare and send data to Firebase
      await _sendDataToRtdb(pos, now, batteryLevel, isOnline);

    } catch (e) {
       debugPrint('[TRACKER] Error processing position update: $e');
    }
  }

  Future<void> _sendDataToRtdb(Position pos, DateTime now, int batteryLevel, bool isOnline) async {
      final isoTimestamp = now.toUtc().toIso8601String();
      final unixTimestamp = (now.millisecondsSinceEpoch / 1000).round();

      // Data for the web dashboard (/locations)
      final dashboardLocationData = {
          "lat": pos.latitude,
          "lon": pos.longitude,
          "speed_kmh": double.parse((pos.speed * 3.6).toStringAsFixed(1)),
          "heading": double.parse(pos.heading.toStringAsFixed(1)),
          "phone_battery": batteryLevel,
          "status": "ON_ROUTE",
          "ts": unixTimestamp,
          "lastSeen": unixTimestamp,
      };

      // Detailed log data for trip history (/trips)
      final logData = {
        'timestamp': isoTimestamp,
        'driverId': driverId,
        'coordinates': {'latitude': pos.latitude, 'longitude': pos.longitude},
        'speed': {'metersPerSecond': pos.speed, 'kilometersPerHour': pos.speed * 3.6},
        'accuracy': pos.accuracy,
        'altitude': pos.altitude,
        'heading': pos.heading,
        'battery': batteryLevel,
        'deviceInfo': {'isOnline': isOnline, 'mocked': pos.isMocked},
      };

      // Batch write operations for atomicity
      final Map<String, dynamic> updates = {};
      final sanitizedTimestamp = isoTimestamp.replaceAll(RegExp(r'[\.\#\$\[\]]'), '_');

      updates['/locations/$vehicleId'] = dashboardLocationData;
      updates['/presence/$vehicleId/online'] = true;
      updates['/presence/$vehicleId/ts'] = unixTimestamp;
      updates['/trips/$shipmentId/logs/$sanitizedTimestamp'] = logData;

      await _db.update(updates).catchError((error) {
          debugPrint("Firebase update failed: $error");
          // Here you could implement offline storage logic if needed
      });
  }

  Future<bool> _ensureLocationPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
            return false;
        }
    }
    if (permission == LocationPermission.deniedForever) {
        return false;
    }
    return true;
  }
}
