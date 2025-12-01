import 'package:equatable/equatable.dart';

enum TrackingStatus { idle, active, paused }

class TrackingState extends Equatable {
  final TrackingStatus status;
  final double? currentSpeed;
  final double? latitude;
  final double? longitude;
  final int? batteryLevel;
  final bool isOnline;
  final int offlineLogsCount;
  final String? shipmentId;
  final String? vehicleId;

  const TrackingState({
    this.status = TrackingStatus.idle,
    this.currentSpeed,
    this.latitude,
    this.longitude,
    this.batteryLevel,
    this.isOnline = false,
    this.offlineLogsCount = 0,
    this.shipmentId,
    this.vehicleId,
  });

  TrackingState copyWith({
    TrackingStatus? status,
    double? currentSpeed,
    double? latitude,
    double? longitude,
    int? batteryLevel,
    bool? isOnline,
    int? offlineLogsCount,
    String? shipmentId,
    String? vehicleId,
  }) {
    return TrackingState(
      status: status ?? this.status,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isOnline: isOnline ?? this.isOnline,
      offlineLogsCount: offlineLogsCount ?? this.offlineLogsCount,
      shipmentId: shipmentId ?? this.shipmentId,
      vehicleId: vehicleId ?? this.vehicleId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentSpeed,
        latitude,
        longitude,
        batteryLevel,
        isOnline,
        offlineLogsCount,
        shipmentId,
        vehicleId,
      ];
}
