
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AdminTrackDetailScreen extends StatefulWidget {
  final String vehicleId;
  const AdminTrackDetailScreen({super.key, required this.vehicleId});

  @override
  State<AdminTrackDetailScreen> createState() => _AdminTrackDetailScreenState();
}

class _AdminTrackDetailScreenState extends State<AdminTrackDetailScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  late final DatabaseReference _locationRef; // Made non-final and initialized in initState
  StreamSubscription? _locationSubscription;

  Marker? _vehicleMarker;
  CameraPosition? _initialCameraPosition;

  // Removed the initializer from here

  @override
  void initState() {
    super.initState();
    // Initialize _locationRef here using the widget's vehicleId
    _locationRef = FirebaseDatabase.instance.ref('locations/${widget.vehicleId}');
    _listenToLocationUpdates();
  }

  void _listenToLocationUpdates() {
    _locationSubscription = _locationRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        // Use num to be more flexible with integer or double values from Firebase
        final lat = data['lat'] as num?;
        final lon = data['lon'] as num?;
        final heading = data['heading'] as num?;

        if (lat != null && lon != null) {
          final newPosition = LatLng(lat.toDouble(), lon.toDouble());

          setState(() {
            _vehicleMarker = Marker(
              markerId: MarkerId(widget.vehicleId),
              position: newPosition,
              rotation: heading?.toDouble() ?? 0.0,
              infoWindow: InfoWindow(title: widget.vehicleId),
              anchor: const Offset(0.5, 0.5),
              flat: true, 
            );

            // Use null-aware assignment as suggested by the analyzer
            _initialCameraPosition ??= CameraPosition(target: newPosition, zoom: 16.0);
          });
          _moveCamera(newPosition);
        }
      }
    });
  }

  Future<void> _moveCamera(LatLng position) async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: position, zoom: 16.0),
    ));
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tracking: ${widget.vehicleId}'),
      ),
      body: _initialCameraPosition == null
          ? const Center(child: Text("Waiting for location data..."))
          : GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: _initialCameraPosition!,
              onMapCreated: (GoogleMapController controller) {
                _controller.complete(controller);
              },
              markers: _vehicleMarker != null ? {_vehicleMarker!} : {},
            ),
    );
  }
}
