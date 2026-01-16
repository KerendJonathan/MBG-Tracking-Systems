import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../firebase_options.dart';

class BackgroundService {
  static const String _notificationChannelId = 'mbg_tracking_channel';
  static const String _notificationChannelName = 'MBG Tracking Service';
  static const int _notificationId = 888;

  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _notificationChannelId,
      _notificationChannelName,
      description: 'This channel is used for MBG driver tracking',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: _notificationChannelId,
        initialNotificationTitle: 'MBG Tracking',
        initialNotificationContent: 'Initializing...',
        foregroundServiceNotificationId: _notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await Hive.initFlutter();
    await Hive.openBox<Map>('offline_gps_logs');

    var shipmentId = '';
    var vehicleId = '';

    service.on('setShipmentId').listen((event) {
      shipmentId = (event?['shipmentId'] as String?) ?? '';
    });

    service.on('setVehicleId').listen((event) {
      vehicleId = (event?['vehicleId'] as String?) ?? '';
    });

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    if (service is AndroidServiceInstance) {
      service.on('stopService').listen((event) {
        service.stopSelf();
      });

      service.on('setAsForeground').listen((event) {
        service.setAsForegroundService();
      });

      service.on('setAsBackground').listen((event) {
        service.setAsBackgroundService();
      });
    }

    Timer.periodic(const Duration(seconds: 5), (timer) async {
      if (service is AndroidServiceInstance) {
        if (await service.isForegroundService()) {
          if (shipmentId.isEmpty || vehicleId.isEmpty) {
            return;
          }

          try {
            // Get current position
            final position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                 accuracy: LocationAccuracy.high,
              )
            );

            // Get battery level
            final battery = Battery();
            final batteryLevel = await battery.batteryLevel;

            // Check connectivity
            final connectivity = Connectivity();
            final connectivityResult = await connectivity.checkConnectivity();
            final isOnline = !connectivityResult.contains(ConnectivityResult.none);

            final gpsData = {
              'id': '${DateTime.now().millisecondsSinceEpoch}',
              'shipmentId': shipmentId,
              'lat': position.latitude,
              'lng': position.longitude,
              'speed': position.speed,
              'heading': position.heading,
              'batteryLevel': batteryLevel,
              'timestamp': DateTime.now().toIso8601String(),
            };

            if (isOnline) {
              // Send to Firebase
              try {
                final dbRef = FirebaseDatabase.instance.ref('locations/$vehicleId');
                await dbRef.set({
                  'lat': position.latitude,
                  'lng': position.longitude,
                  'speed': position.speed,
                  'heading': position.heading,
                  'batteryLevel': batteryLevel,
                  'timestamp': DateTime.now().toIso8601String(),
                  'lastSeen': DateTime.now().toIso8601String(),
                });

                // Save history
                final historyRef = FirebaseDatabase.instance
                    .ref('gps_logs/$shipmentId/${gpsData['id']}');
                await historyRef.set(gpsData);

                // Sync offline logs
                await _syncOfflineLogs(vehicleId);

                // Update notification
                flutterLocalNotificationsPlugin.show(
                  _notificationId,
                  'MBG Tracking Active',
                  'Speed: ${position.speed.toStringAsFixed(1)} m/s | Battery: $batteryLevel% | Online',
                  const NotificationDetails(
                    android: AndroidNotificationDetails(
                      _notificationChannelId,
                      _notificationChannelName,
                      icon: 'ic_bg_service_small',
                      ongoing: true,
                      importance: Importance.low,
                      priority: Priority.low,
                    ),
                  ),
                );
              } catch (e) {
                // Save offline if sync fails
                await _saveOffline(gpsData);
              }
            } else {
              // Save offline
              await _saveOffline(gpsData);
              
              // Update notification - Offline mode
              final box = Hive.box<Map>('offline_gps_logs');
              flutterLocalNotificationsPlugin.show(
                _notificationId,
                'MBG Tracking Active (Offline)',
                'Speed: ${position.speed.toStringAsFixed(1)} m/s | Battery: $batteryLevel% | Pending: ${box.length}',
                const NotificationDetails(
                  android: AndroidNotificationDetails(
                    _notificationChannelId,
                    _notificationChannelName,
                    icon: 'ic_bg_service_small',
                    ongoing: true,
                    importance: Importance.low,
                    priority: Priority.low,
                  ),
                ),
              );
            }

            // Send update to UI
            service.invoke(
              'update',
              {
                'current_position': {
                  'lat': position.latitude,
                  'lng': position.longitude,
                  'speed': position.speed,
                },
                'battery': batteryLevel,
                'online': isOnline,
              },
            );
          } catch (e) {
            // Log error for debugging
            debugPrint('Location tracking error: $e');
          }
        }
      }
    });
  }

  static Future<void> _saveOffline(Map<String, dynamic> gpsData) async {
    try {
      final box = Hive.box<Map>('offline_gps_logs');
      await box.put(gpsData['id'], gpsData);
    } catch (e) {
      debugPrint('Error saving offline: $e');
    }
  }

  static Future<void> _syncOfflineLogs(String vehicleId) async {
    try {
      final box = Hive.box<Map>('offline_gps_logs');
      final logs = box.values.toList();

      for (final log in logs) {
        try {
          final data = Map<String, dynamic>.from(log);
          
          // Send location update
          final dbRef = FirebaseDatabase.instance.ref('locations/$vehicleId');
          await dbRef.set({
            'lat': data['lat'],
            'lng': data['lng'],
            'speed': data['speed'],
            'heading': data['heading'],
            'batteryLevel': data['batteryLevel'],
            'timestamp': data['timestamp'],
            'lastSeen': DateTime.now().toIso8601String(),
          });

          // Save to history
          final historyRef = FirebaseDatabase.instance
              .ref('gps_logs/${data['shipmentId']}/${data['id']}');
          await historyRef.set(data);

          // Delete from offline storage
          await box.delete(data['id']);
        } catch (e) {
          // Stop syncing if any fails
          break;
        }
      }
    } catch (e) {
      debugPrint('Error syncing offline logs: $e');
    }
  }
}
