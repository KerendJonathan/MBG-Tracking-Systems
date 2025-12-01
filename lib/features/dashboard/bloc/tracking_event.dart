import 'package:equatable/equatable.dart';

abstract class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

class TrackingStarted extends TrackingEvent {
  final String shipmentId;
  final String vehicleId;

  const TrackingStarted({
    required this.shipmentId,
    required this.vehicleId,
  });

  @override
  List<Object?> get props => [shipmentId, vehicleId];
}

class TrackingStopped extends TrackingEvent {}

class TrackingUpdated extends TrackingEvent {
  final double speed;
  final double lat;
  final double lng;
  final int battery;
  final bool online;

  const TrackingUpdated({
    required this.speed,
    required this.lat,
    required this.lng,
    required this.battery,
    required this.online,
  });

  @override
  List<Object?> get props => [speed, lat, lng, battery, online];
}
