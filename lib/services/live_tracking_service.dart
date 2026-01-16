import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

// Utility functions from prompt
double msToKmh(double mps) => (mps.isNaN ? 0 : mps) * 3.6;

double normalizeHeading(double h) {
  if (h.isNaN) return 0;
  var d = h % 360;
  return d < 0 ? d + 360 : d;
}

/// Ensures all necessary location permissions are granted.
Future<bool> ensureLocationPermission() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    if (kDebugMode) {
      print('[TrackingService] Location services are disabled.');
    }
    // Optionally, you could throw an exception or return a specific error code
    return false;
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      if (kDebugMode) {
        print('[TrackingService] Location permissions are denied.');
      }
      return false;
    }
  }

  if (permission == LocationPermission.deniedForever) {
    if (kDebugMode) {
      print('[TrackingService] Location permissions are permanently denied, we cannot request permissions.');
    }
    return false;
  }

  // Check for background location permission if required
  // This might need a more complex UI flow to guide the user
  // For now, we assume foreground is sufficient to start
  return true;
}


class Tracker {
  final String vehicleId;
  final _db = FirebaseDatabase.instance.ref();
  final _battery = Battery();
  StreamSubscription<Position>? _positionSubscription;
  
  DateTime _lastSent = DateTime.fromMillisecondsSinceEpoch(0);
  double? _lastSpeed;
  Position? _lastPosition;


  Tracker(this.vehicleId);

  Stream<Position> positionStream() => Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 10, // meters, as per prompt
        ),
      );

  Future<void> start() async {
    if (kDebugMode) {
      print('[Tracker] Starting tracker for vehicle: $vehicleId');
    }
    // Stop any existing subscription
    await stop();

    _positionSubscription = positionStream().listen((pos) async {
      final now = DateTime.now().toUtc();
      
      // Policy conditions
      final timeDelta = now.difference(_lastSent).inSeconds;
      final speedKmh = msToKmh(pos.speed);
      final speedDelta = (_lastSpeed != null) ? (speedKmh - _lastSpeed!).abs() : 100.0;
      final distanceDelta = (_lastPosition != null) ? Geolocator.distanceBetween(
          _lastPosition!.latitude, _lastPosition!.longitude,
          pos.latitude, pos.longitude
      ) : 100.0;


      final shouldSend = timeDelta >= 5 || distanceDelta >= 10 || speedDelta >= 2.0;

      if (!shouldSend) {
          if (kDebugMode) {
            print('[Tracker] Data not sent. Conditions not met: timeΔ=${timeDelta}s, distΔ=${distanceDelta.toStringAsFixed(1)}m, speedΔ=${speedDelta.toStringAsFixed(1)}km/h');
          }
          return;
      }

      if (kDebugMode) {
        print('[Tracker] Sending location update for $vehicleId. Pos: ${pos.latitude}, ${pos.longitude}');
      }
      
      final batt = await _battery.batteryLevel;
      final ts = (now.millisecondsSinceEpoch / 1000).floor();
      final heading = normalizeHeading(pos.heading);

      final data = {
        "lat": pos.latitude,
        "lon": pos.longitude,
        "speed_kmh": double.parse(speedKmh.toStringAsFixed(1)),
        "heading": double.parse(heading.toStringAsFixed(1)),
        "phone_battery": batt,
        "status": "ON_ROUTE",
        "ts": ts,
        "lastSeen": ts,
        if (batt <= 15) "low_battery": true,
      };

      try {
        await _db.child('locations/$vehicleId').update(data);
        _lastSent = now;
        _lastSpeed = speedKmh;
        _lastPosition = pos;
      } catch (e) {
        if (kDebugMode) {
          print('[Tracker] Error writing to RTDB: $e. TODO: Implement offline buffer.');
        }
        // TODO: masukkan ke buffer lokal (queue) dan retry backoff
      }
    },
    onError: (error) {
       if (kDebugMode) {
          print('[Tracker] Error in position stream: $error');
       }
    });
  }
  
  Future<void> stop() async {
     if (kDebugMode) {
      print('[Tracker] Stopping tracker for vehicle: $vehicleId');
    }
    await _positionSubscription?.cancel();
    _positionSubscription = null;
  }
}

// --- Background Service Integration ---

Future<void> initializeTrackingService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStartService,
      autoStart: true,
      isForegroundMode: true,
      foregroundServiceNotificationId: 555,
      initialNotificationTitle: 'MBG Tracking',
      initialNotificationContent: 'Mengirim data lokasi...',
    ),
    iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStartService,
    ),
  );
}

@pragma('vm:entry-point')
void onStartService(ServiceInstance service) async {
  // TODO: Initialize Firebase if not already done in the main app entry point
  // await Firebase.initializeApp();

  final trackerHolder = <String, Tracker>{};

  service.on('setVehicle').listen((event) async {
    final vehicleId = event?['vehicleId'] as String?;
    if (vehicleId == null || vehicleId.isEmpty) return;

    // Stop previous tracker if it exists
    trackerHolder[vehicleId]?.stop();
    
    // Check permissions
    final hasPermission = await ensureLocationPermission();
    if (!hasPermission) {
       if (kDebugMode) {
        print('[BGService] Location permission not granted. Cannot start tracker.');
      }
      return;
    }
    
    if (kDebugMode) {
      print('[BGService] Setting up tracker for vehicle: $vehicleId');
    }
    final tracker = Tracker(vehicleId);
    trackerHolder[vehicleId] = tracker;
    tracker.start();
  });

  service.on('stopTracking').listen((event) {
     final vehicleId = event?['vehicleId'] as String?;
     if(vehicleId != null && trackerHolder.containsKey(vehicleId)) {
        trackerHolder[vehicleId]!.stop();
        trackerHolder.remove(vehicleId);
        if (kDebugMode) {
          print('[BGService] Stopped tracking for vehicle: $vehicleId');
        }
     }
  });

  service.on('stop').listen((_) {
    // Stop all trackers
    for (var tracker in trackerHolder.values) {
      tracker.stop();
    }
    trackerHolder.clear();
    service.stopSelf();
     if (kDebugMode) {
      print('[BGService] Service stopped.');
    }
  });
}
