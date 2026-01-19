import 'dart:async';
import 'dart:ui';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';

import '../firebase_options.dart';

/// Sanitize Firebase RTDB keys (disallow . # $ [ ] / :)
String sanitizeKey(String input) =>
    input.replaceAll(RegExp(r'[.#$/\[\]:]'), '_');

// --- Background Service Integration ---
Future<void> initializeTrackingService() async {
  const channel = AndroidNotificationChannel(
    'mbg_tracking_channel',
    'MBG Tracking Service',
    description: 'Foreground service channel for live trip tracking',
    importance: Importance.low,
  );
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
  await flutterLocalNotificationsPlugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStartService,
      autoStart: false,
      isForegroundMode: true,
      foregroundServiceTypes: [
        AndroidForegroundType.location,
        AndroidForegroundType.dataSync,
      ],
      foregroundServiceNotificationId: 888,
      initialNotificationTitle: 'MBG Tracking Service',
      initialNotificationContent: 'Waiting for trip to start...',
      notificationChannelId: 'mbg_tracking_channel',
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
  DartPluginRegistrant.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  Tracker? currentTracker;

  service.on('start').listen((event) async {
    final shipmentId = event?['shipmentId'] as String?;
    final vehicleId = event?['vehicleId'] as String?;
    final driverId = event?['driverId'] as String?;

    if (shipmentId == null || vehicleId == null || driverId == null) {
      return;
    }

    if (service is AndroidServiceInstance) {
      await service.setAsForegroundService();
    }

    await currentTracker?.stop();
    currentTracker = Tracker(shipmentId, vehicleId, driverId, service);
    await currentTracker!.start();

    if (service is AndroidServiceInstance) {
      await service.setForegroundNotificationInfo(
        title: 'MBG Tracking Active',
        content: 'Shipment $shipmentId | Vehicle $vehicleId',
      );
    }
  });

  service.on('setNotification').listen((event) async {
    if (service is AndroidServiceInstance) {
      final androidService = service;
      await androidService.setForegroundNotificationInfo(
        title: (event?['title'] as String?) ?? 'MBG Tracking Service',
        content: (event?['content'] as String?) ?? '',
      );
    }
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
  Position? _lastSentPosition;
  DateTime? _lastSentTime;
  final List<Future<void> Function()> _pendingUpdates = [];
  bool _isFlushing = false;
  Duration _retryDelay = const Duration(seconds: 2);

  Tracker(this.shipmentId, this.vehicleId, this.driverId, this.service);

  Future<void> start() async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) return;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('[TRACKER] Location service disabled.');
      return;
    }

    final safeVehicleId = sanitizeKey(vehicleId);

    await _db.child('presence').child(safeVehicleId).set({
      'online': true,
      'ts': ServerValue.timestamp,
    });
    await _db.child('locations').child(safeVehicleId).child('status').set('ON_ROUTE');

    if (service is AndroidServiceInstance) {
      final androidService = service as AndroidServiceInstance;
      await androidService.setForegroundNotificationInfo(
        title: 'MBG Tracking Active',
        content: 'Shipment $shipmentId | Vehicle $vehicleId',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _lastPosition = position;
      await _processAndSendData(position);
    } catch (e) {
      debugPrint('[TRACKER] Initial location error: $e');
    }

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 0,
      ),
    ).listen((position) {
      _lastPosition = position;
      _processAndSendData(position);
    }, onError: (error) => debugPrint('[TRACKER] Stream Error: $error'));

    // Heartbeat every 5 seconds
    _periodicSender = Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (_lastPosition != null) {
        _processAndSendData(_lastPosition!);
      }
    });
  }

  Future<void> stop() async {
    _periodicSender?.cancel();
    await _positionSubscription?.cancel();

    final safeVehicleId = sanitizeKey(vehicleId);
    await _db.child('presence').child(safeVehicleId).update({'online': false, 'ts': ServerValue.timestamp});
    await _db.child('locations').child(safeVehicleId).update({'status': 'OFFLINE', 'online': false});

    _positionSubscription = null;
    _periodicSender = null;
  }

  Future<void> _processAndSendData(Position pos) async {
    try {
      final now = DateTime.now();
      final batteryLevel = await _battery.batteryLevel;
      final connectivityResult = await _connectivity.checkConnectivity();
      final isOnline = connectivityResult != ConnectivityResult.none;
      final speedMsClean = pos.speed < 0.3 ? 0.0 : pos.speed;
      final speedKmhClean = double.parse((speedMsClean * 3.6).toStringAsFixed(1));
      final shouldSend = _shouldSend(now, pos, speedKmhClean);

      // Push to UI
      service.invoke('update', {
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'speed_ms': speedMsClean,
        'battery_level': batteryLevel,
        'is_online': isOnline,
      });

      // Push to RTDB only when needed
      if (shouldSend) {
        await _sendDataToRtdb(pos, now, batteryLevel, isOnline, speedKmh: speedKmhClean);
        _lastSentTime = now;
        _lastSentPosition = pos;
      }
    } catch (e) {
      debugPrint('[TRACKER] Error processing position update: $e');
    }
  }

  Future<void> _sendDataToRtdb(
    Position pos,
    DateTime now,
    int batteryLevel,
    bool isOnline, {
    String overrideStatus = 'ON_ROUTE',
    double? speedKmh,
  }) async {
    final safeVehicleId = sanitizeKey(vehicleId);
    final safeShipmentId = sanitizeKey(shipmentId);
    if (safeVehicleId.isEmpty || safeShipmentId.isEmpty) {
      debugPrint('[TRACKER] Skip update: empty vehicleId/shipmentId after sanitize.');
      return;
    }

    final unixTimestamp = (now.toUtc().millisecondsSinceEpoch / 1000).round();
    final headingClean = double.parse(pos.heading.toStringAsFixed(1));
    final speedKmhVal = speedKmh ?? double.parse((pos.speed * 3.6).toStringAsFixed(1));
    final batteryClean = batteryLevel.clamp(0, 100);

    final locationPayload = {
      'lat': pos.latitude,
      'lon': pos.longitude,
      'speed_kmh': speedKmhVal,
      'heading': headingClean,
      'phone_battery': batteryClean,
      'low_battery': batteryClean <= 15,
      'status': overrideStatus,
      'ts': unixTimestamp,
      'lastSeen': unixTimestamp,
      'online': true,
    };

    final logPayload = {
      'timestamp': now.toUtc().toIso8601String(),
      'driverId': driverId,
      'coordinates': {'latitude': pos.latitude, 'longitude': pos.longitude},
      'speed': {'metersPerSecond': pos.speed, 'kilometersPerHour': speedKmhVal},
      'accuracy': pos.accuracy,
      'altitude': pos.altitude,
      'heading': pos.heading,
      'battery': batteryClean,
      'deviceInfo': {'isOnline': isOnline, 'mocked': pos.isMocked},
    };

    _enqueueUpdate(() async {
      await _db.child('locations').child(safeVehicleId).update(locationPayload);
      await _db.child('presence').child(safeVehicleId).update({
        'online': true,
        'ts': unixTimestamp,
      });
      await _db
          .child('trips')
          .child(safeShipmentId)
          .child('logs')
          .child(sanitizeKey(logPayload['timestamp'] as String))
          .set(logPayload);
      await _db.child('driverVehicleMap').child(driverId).set(safeVehicleId);
    });

    debugPrint(
        '[TRACKER] Enqueued -> lat:${pos.latitude}, lon:${pos.longitude}, speedKmh:$speedKmhVal, batt:$batteryClean, online:$isOnline');

    if (service is AndroidServiceInstance) {
      final androidService = service as AndroidServiceInstance;
      await androidService.setForegroundNotificationInfo(
        title: 'MBG Tracking Active',
        content: 'Battery $batteryClean% • ${speedKmhVal.toStringAsFixed(1)} km/h',
      );
    }
  }

  void _enqueueUpdate(Future<void> Function() sendFn) {
    _pendingUpdates.add(sendFn);
    _flushQueue();
  }

  void _flushQueue() async {
    if (_isFlushing) return;
    _isFlushing = true;
    while (_pendingUpdates.isNotEmpty) {
      final fn = _pendingUpdates.first;
      try {
        await fn();
        _pendingUpdates.removeAt(0);
        _retryDelay = const Duration(seconds: 2);
      } catch (e) {
        debugPrint('[TRACKER] Firebase update failed (queue): $e');
        final delay = _retryDelay;
        _retryDelay = Duration(seconds: (_retryDelay.inSeconds * 2).clamp(2, 60));
        _isFlushing = false;
        Future.delayed(delay, _flushQueue);
        return;
      }
    }
    _isFlushing = false;
  }

  bool _shouldSend(DateTime now, Position pos, double speedKmh) {
    if (_lastSentTime == null || _lastSentPosition == null) return true;
    if (now.difference(_lastSentTime!).inSeconds >= 5) return true;
    final distance = Geolocator.distanceBetween(
      _lastSentPosition!.latitude,
      _lastSentPosition!.longitude,
      pos.latitude,
      pos.longitude,
    );
    if (distance >= 10) return true;
    final lastSpeedKmh = (_lastSentPosition!.speed * 3.6);
    if ((speedKmh - lastSpeedKmh).abs() >= 2) return true;
    return false;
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
