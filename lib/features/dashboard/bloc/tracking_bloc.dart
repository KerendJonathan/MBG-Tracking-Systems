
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

  TrackingBloc(this._authBloc)
      : super(const TrackingState()) {

    on<TrackingStarted>(_onTrackingStarted);
    on<TrackingStopped>(_onTrackingStopped);
    on<TrackingStatusSubscriptionRequested>(_onSubscriptionRequested);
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
    final double? lat = event.data['latitude'];
    final double? lon = event.data['longitude'];
    final double? speed = event.data['speed_ms'];
    final int? battery = event.data['battery_level'];
    final bool? isOnline = event.data['is_online'];

    emit(state.copyWith(
      latitude: lat,
      longitude: lon,
      currentSpeed: speed,
      batteryLevel: battery,
      isOnline: isOnline,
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
      bool isRunning = await service.isRunning();
      if (!isRunning) {
          await service.startService();
      }

      service.invoke('start', {
        'shipmentId': event.shipmentId,
        'vehicleId': vehicleId,
        'driverId': user.uid, 
      });

    } catch (e) {
      emit(state.copyWith(status: TrackingStatus.error, error: 'Failed to start tracking: ${e.toString()}'));
    }
  }

  Future<String?> _fetchVehicleIdForDriver(String driverId) async {
    try {
      final snapshot = await _db.child('driverVehicleMap/$driverId').get();
      if (snapshot.exists) {
        return snapshot.value as String?;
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
    emit(const TrackingState(status: TrackingStatus.idle));
  }

  @override
  Future<void> close() {
    _bgServiceSubscription?.cancel();
    return super.close();
  }
}
