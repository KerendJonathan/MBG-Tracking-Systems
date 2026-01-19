
import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import 'tracking_event.dart';
import 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final AuthBloc _authBloc;
  final _db = FirebaseDatabase.instance.ref();
  StreamSubscription? _bgServiceSubscription;
  StreamSubscription<DatabaseEvent>? _rtdbLocationSubscription;
  StreamSubscription<DatabaseEvent>? _rtdbPresenceSubscription;

  TrackingBloc(this._authBloc)
      : super(const TrackingState()) {

    on<TrackingStarted>(_onTrackingStarted);
    on<TrackingStopped>(_onTrackingStopped);
    on<TrackingStatusSubscriptionRequested>(_onSubscriptionRequested);
    on<TrackingRefreshRequested>(_onRefreshRequested);
    on<TrackingDataUpdated>(_onDataUpdated);
  }

  void _onSubscriptionRequested(
    TrackingStatusSubscriptionRequested event,
    Emitter<TrackingState> emit,
  ) {
    _bgServiceSubscription?.cancel();
    _bgServiceSubscription = FlutterBackgroundService().on('update').listen((data) {
       if (data != null) {
          add(TrackingDataUpdated(data));
       }
    });
  }

  void _onDataUpdated(TrackingDataUpdated event, Emitter<TrackingState> emit) {
    final data = event.data;
    final currentPosition = data['current_position'];

    // Primary payload from background service
    final latService = _toDouble(currentPosition is Map ? currentPosition['lat'] : data['latitude']);
    final lonService = _toDouble(currentPosition is Map ? currentPosition['lng'] : data['longitude']);
    final speedMsService = _toDouble(currentPosition is Map ? currentPosition['speed'] : data['speed_ms']);
    final batteryService = _toInt(data['battery_level'] ?? data['battery'] ?? data['batteryLevel']);

    // Fallback payload from RTDB (locations/{vehicleId})
    final latRtdb = _toDouble(data['lat']);
    final lonRtdb = _toDouble(data['lon']);
    final speedKmhRtdb = _toDouble(data['speed_kmh']);
    final batteryRtdb = _toInt(data['phone_battery']);

    // Choose best available values (prefer live service, then existing UI state, then RTDB)
    final lat = latService ?? state.latitude ?? latRtdb;
    final lon = lonService ?? state.longitude ?? lonRtdb;
    final speedMs = speedMsService ?? state.currentSpeed ?? (speedKmhRtdb != null ? speedKmhRtdb / 3.6 : null);
    final battery = batteryService ?? state.batteryLevel ?? batteryRtdb;

    // Online status: prefer explicit boolean flags (service/presence), ignore location.status to avoid stale OFFLINE
    final isOnlineRaw = data['is_online'] ?? data['online'];
    bool? isOnline;
    if (isOnlineRaw is bool) {
      isOnline = isOnlineRaw;
    }

    emit(state.copyWith(
      latitude: lat,
      longitude: lon,
      currentSpeed: speedMs,
      batteryLevel: battery,
      isOnline: isOnline ?? state.isOnline,
    ));
  }

  Future<void> _onTrackingStarted(
    TrackingStarted event,
    Emitter<TrackingState> emit,
  ) async {
    final authState = _authBloc.state;
    if (authState is! AuthAuthenticated) {
        emit(state.copyWith(status: TrackingStatus.error, error: 'User not authenticated.'));
        return;
    }
    final user = authState.user;

    try {
      emit(state.copyWith(status: TrackingStatus.active, shipmentId: event.shipmentId, vehicleId: null));

      final vehicleId = await _fetchVehicleIdForDriver(user.uid);
      if (vehicleId == null) {
        emit(state.copyWith(status: TrackingStatus.error, error: 'No vehicle assigned to this driver.'));
        return;
      }
      
      emit(state.copyWith(vehicleId: vehicleId));

      final service = FlutterBackgroundService();
      // Force-stop any previous instance so we use the latest isolate config
      if (await service.isRunning()) {
        service.invoke('stop');
        await Future.delayed(const Duration(milliseconds: 400));
      }
      await service.startService();
      // Wait until the background isolate is ready (max ~2s)
      bool isRunning = false;
      for (int i = 0; i < 10; i++) {
        if (await service.isRunning()) {
          isRunning = true;
          break;
        }
        await Future.delayed(const Duration(milliseconds: 200));
      }
      if (!isRunning) {
        emit(state.copyWith(status: TrackingStatus.error, error: 'Background service failed to start.'));
        return;
      }

      service.invoke('start', {
        'shipmentId': event.shipmentId,
        'vehicleId': vehicleId,
        'driverId': user.uid, 
      });
      service.invoke('setNotification', {
        'title': 'MBG Tracking Active',
        'content': 'Shipment ${event.shipmentId} | Vehicle $vehicleId',
      });
      // safety re-send notification a moment later in case isolate was still warming up
      Future.delayed(const Duration(seconds: 1), () {
        service.invoke('setNotification', {
          'title': 'MBG Tracking Active',
          'content': 'Shipment ${event.shipmentId} | Vehicle $vehicleId',
        });
      });

      // Optimistic update to show "connecting" before first data arrives
      emit(state.copyWith(
        status: TrackingStatus.active,
        isOnline: true,
      ));

    } catch (e) {
      emit(state.copyWith(status: TrackingStatus.error, error: 'Failed to start tracking: ${e.toString()}'));
    }
  }

  Future<String?> _fetchVehicleIdForDriver(String driverId) async {
    try {
      final snapshot = await _db.child('driverVehicleMap/$driverId').get();
      if (snapshot.exists) {
        final value = snapshot.value;
        if (value is String) {
          return value;
        }
        if (value is Map) {
          final vehicleId = value['vehicleId'] ?? value['id'];
          if (vehicleId is String) {
            return vehicleId;
          }
        }
      }
      final vehiclesSnapshot = await _db
          .child('vehicles')
          .orderByChild('lastDriverId')
          .equalTo(driverId)
          .get();
      if (vehiclesSnapshot.exists) {
        final data = vehiclesSnapshot.value;
        if (data is Map) {
          final entries = data.entries.toList();
          if (entries.isNotEmpty) {
            final vehicleId = entries.first.key.toString();
            await _db.child('driverVehicleMap/$driverId').set(vehicleId);
            return vehicleId;
          }
        }
      }
      return null;
    } catch (e) {
      // Handle potential DB errors
      return null;
    }
  }

  Future<void> _onTrackingStopped(
    TrackingStopped event,
    Emitter<TrackingState> emit,
  ) async {
    FlutterBackgroundService().invoke('stop');
    FlutterBackgroundService().invoke('setNotification', {
      'title': 'MBG Tracking Service',
      'content': 'Waiting for trip to start...',
    });
    await _rtdbLocationSubscription?.cancel();
    _rtdbLocationSubscription = null;
    await _rtdbPresenceSubscription?.cancel();
    _rtdbPresenceSubscription = null;
    emit(const TrackingState(status: TrackingStatus.idle));
  }

  Future<void> _onRefreshRequested(
    TrackingRefreshRequested event,
    Emitter<TrackingState> emit,
  ) async {
    final authState = _authBloc.state;
    if (authState is! AuthAuthenticated) return;
    final user = authState.user;
    final shipmentId = state.shipmentId;
    final vehicleId = state.vehicleId;
    if (shipmentId == null || vehicleId == null) return;

    final service = FlutterBackgroundService();
    if (!await service.isRunning()) {
      await service.startService();
      await Future.delayed(const Duration(milliseconds: 400));
    }
    service.invoke('start', {
      'shipmentId': shipmentId,
      'vehicleId': vehicleId,
      'driverId': user.uid,
    });
    service.invoke('setNotification', {
      'title': 'MBG Tracking Active',
      'content': 'Shipment $shipmentId | Vehicle $vehicleId',
    });
  }

  @override
  Future<void> close() {
    _bgServiceSubscription?.cancel();
    _rtdbLocationSubscription?.cancel();
    _rtdbPresenceSubscription?.cancel();
    return super.close();
  }

  double? _toDouble(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  int? _toInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}
