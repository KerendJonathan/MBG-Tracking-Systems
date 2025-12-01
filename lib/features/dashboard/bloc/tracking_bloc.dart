import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../../../services/permission_service.dart';
import '../../../services/offline_storage_service.dart';
import 'tracking_event.dart';
import 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final PermissionService _permissionService;
  final OfflineStorageService _offlineStorage;

  TrackingBloc(this._permissionService, this._offlineStorage)
      : super(const TrackingState()) {
    on<TrackingStarted>(_onTrackingStarted);
    on<TrackingStopped>(_onTrackingStopped);
    on<TrackingUpdated>(_onTrackingUpdated);

    _listenToBackgroundService();
  }

  void _listenToBackgroundService() {
    final service = FlutterBackgroundService();
    service.on('update').listen((event) {
      if (event is Map<String, dynamic>) {
        final data = event;
        final position = data['current_position'] as Map<String, dynamic>;
        
        add(TrackingUpdated(
          speed: position['speed'] as double,
          lat: position['lat'] as double,
          lng: position['lng'] as double,
          battery: data['battery'] as int,
          online: data['online'] as bool,
        ));
      }
    });
  }

  Future<void> _onTrackingStarted(
    TrackingStarted event,
    Emitter<TrackingState> emit,
  ) async {
    final hasPermissions = await _permissionService.hasLocationPermissions();
    if (!hasPermissions) {
      throw Exception('Location permissions not granted');
    }

    final service = FlutterBackgroundService();
    
    // Store shipment and vehicle info
    service.invoke('setShipmentId', {'shipmentId': event.shipmentId});
    service.invoke('setVehicleId', {'vehicleId': event.vehicleId});

    final isRunning = await service.isRunning();
    if (!isRunning) {
      await service.startService();
    }

    emit(state.copyWith(
      status: TrackingStatus.active,
      shipmentId: event.shipmentId,
      vehicleId: event.vehicleId,
    ));
  }

  Future<void> _onTrackingStopped(
    TrackingStopped event,
    Emitter<TrackingState> emit,
  ) async {
    final service = FlutterBackgroundService();
    service.invoke('stopService');

    emit(state.copyWith(
      status: TrackingStatus.idle,
      currentSpeed: null,
      latitude: null,
      longitude: null,
      batteryLevel: null,
    ));
  }

  Future<void> _onTrackingUpdated(
    TrackingUpdated event,
    Emitter<TrackingState> emit,
  ) async {
    final offlineCount = _offlineStorage.getGPSLogCount();
    
    emit(state.copyWith(
      currentSpeed: event.speed,
      latitude: event.lat,
      longitude: event.lng,
      batteryLevel: event.battery,
      isOnline: event.online,
      offlineLogsCount: offlineCount,
    ));
  }
}
