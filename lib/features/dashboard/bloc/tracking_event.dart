
import 'package:equatable/equatable.dart';

abstract class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

// Triggered by UI to start a trip
class TrackingStarted extends TrackingEvent {
  final String shipmentId;

  const TrackingStarted({required this.shipmentId});

  @override
  List<Object?> get props => [shipmentId];
}

// Triggered by UI to stop a trip
class TrackingStopped extends TrackingEvent {}

// Triggered by the BLoC itself to subscribe to background service updates
class TrackingStatusSubscriptionRequested extends TrackingEvent {}

// Triggered by UI to force refresh data from the device/service
class TrackingRefreshRequested extends TrackingEvent {}

// Internal event to push updates from the background service to the state
class TrackingDataUpdated extends TrackingEvent {
  final Map<String, dynamic> data;

  const TrackingDataUpdated(this.data);

  @override
  List<Object?> get props => [data];
}
