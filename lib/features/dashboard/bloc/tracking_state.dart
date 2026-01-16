
import 'package:equatable/equatable.dart';

enum TrackingStatus { idle, active, error }

class TrackingState extends Equatable {
  const TrackingState({
    this.status = TrackingStatus.idle,
    this.shipmentId,
    this.vehicleId,
    this.latitude,
    this.longitude,
    this.currentSpeed,
    this.batteryLevel,
    this.isOnline = true,
    this.offlineLogsCount = 0,
    this.error,
  });

  final TrackingStatus status;
  final String? shipmentId;
  final String? vehicleId;
  final double? latitude;
  final double? longitude;
  final double? currentSpeed; // in m/s
  final int? batteryLevel;
  final bool isOnline;
  final int offlineLogsCount;
  final String? error;

  TrackingState copyWith({
    TrackingStatus? status,
    String? shipmentId,
    String? vehicleId,
    double? latitude,
    double? longitude,
    double? currentSpeed,
    int? batteryLevel,
    bool? isOnline,
    int? offlineLogsCount,
    String? error,
    bool clearError = false,
  }) {
    return TrackingState(
      status: status ?? this.status,
      shipmentId: shipmentId ?? this.shipmentId,
      vehicleId: vehicleId ?? this.vehicleId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isOnline: isOnline ?? this.isOnline,
      offlineLogsCount: offlineLogsCount ?? this.offlineLogsCount,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        shipmentId,
        vehicleId,
        latitude,
        longitude,
        currentSpeed,
        batteryLevel,
        isOnline,
        offlineLogsCount,
        error,
      ];
}
