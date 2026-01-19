
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

String _sanitizeKey(String input) =>
    input.replaceAll(RegExp(r'[.#$/\\[\\]:]'), '_');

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
  StreamSubscription? _presenceSubscription;

  Marker? _vehicleMarker;
  CameraPosition? _initialCameraPosition;
  Map<String, dynamic>? _lastLocation;
  bool _online = false;
  late final String _safeVehicleId;
  LatLng? _pendingCameraTarget;

  // Removed the initializer from here

  @override
  void initState() {
    super.initState();
    _safeVehicleId = _sanitizeKey(widget.vehicleId);
    _locationRef = FirebaseDatabase.instance.ref('locations/$_safeVehicleId');
    _listenToLocationUpdates();
    _listenToPresence();
  }

  void _listenToLocationUpdates() {
    _locationSubscription = _locationRef.onValue.listen((event) {
      if (event.snapshot.value != null && event.snapshot.value is Map) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        // Use num to be more flexible with integer or double values from Firebase
        final lat = _toDouble(data['lat']);
        final lon = _toDouble(data['lon']);
        final heading = _toDouble(data['heading']);

        if (lat != null && lon != null) {
          final newPosition = LatLng(lat.toDouble(), lon.toDouble());

          setState(() {
            _lastLocation = data;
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

  void _listenToPresence() {
    _presenceSubscription =
        FirebaseDatabase.instance.ref('presence/$_safeVehicleId').onValue.listen((event) {
      if (event.snapshot.value != null && event.snapshot.value is Map) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final online = data['online'] == true;
        setState(() {
          _online = online;
        });
      }
    });
  }

  Future<void> _moveCamera(LatLng position) async {
    if (!_controller.isCompleted) {
      _pendingCameraTarget = position;
      return;
    }
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: position, zoom: 16.0),
    ));
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _presenceSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tracking: ${widget.vehicleId}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildStatsCard(),
            const SizedBox(height: 16),
            _buildMap(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _online ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _online ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: _online ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
              Text(
                widget.vehicleId,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Last Seen', _formatTs(_lastLocation?['lastSeen'])),
            _buildInfoRow('Status', _lastLocation?['status']?.toString() ?? '--'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    final speed = _lastLocation?['speed_kmh'];
    final battery = _lastLocation?['phone_battery'];
    final heading = _lastLocation?['heading'];
    final lat = _lastLocation?['lat'];
    final lon = _lastLocation?['lon'];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Live Metrics', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _metricChip('Speed', speed != null ? '$speed km/h' : '--', Icons.speed, Colors.blue),
                _metricChip('Battery', battery != null ? '$battery%' : '--', Icons.battery_full, Colors.green),
                _metricChip('Heading', heading != null ? heading.toString() : '--', Icons.explore, Colors.orange),
                _metricChip('Lat', lat != null ? lat.toString() : '--', Icons.pin_drop, Colors.red),
                _metricChip('Lon', lon != null ? lon.toString() : '--', Icons.pin_drop, Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final camera = _initialCameraPosition ??
        const CameraPosition(target: LatLng(0, 0), zoom: 2);
    return SizedBox(
      height: 320,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: GoogleMap(
          mapType: MapType.normal,
          initialCameraPosition: camera,
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
            if (_pendingCameraTarget != null) {
              _moveCamera(_pendingCameraTarget!);
              _pendingCameraTarget = null;
            }
          },
          markers: _vehicleMarker != null ? {_vehicleMarker!} : {},
          myLocationButtonEnabled: false,
          compassEnabled: false,
        ),
      ),
    );
  }

  Widget _metricChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatTs(Object? ts) {
    if (ts == null) return '--';
    int? seconds;
    if (ts is int) {
      seconds = ts;
    } else if (ts is num) {
      seconds = ts.toInt();
    } else if (ts is String) {
      seconds = int.tryParse(ts);
    }
    if (seconds == null) return '--';
    final dt = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    return DateFormat('dd MMM yyyy • HH:mm').format(dt);
    // format seperti "16 Jan 2026 • 14:05"
  }

  double? _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
