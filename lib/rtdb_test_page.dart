import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class RtdbTestPage extends StatefulWidget {
  const RtdbTestPage({super.key});

  @override
  State<RtdbTestPage> createState() => _RtdbTestPageState();
}

class _RtdbTestPageState extends State<RtdbTestPage> {
  final _vehicleIdController = TextEditingController(text: 'vehicle_123');
  DatabaseReference? _locationRef;

  @override
  void initState() {
    super.initState();
    _setupLocationRef();
    _vehicleIdController.addListener(_setupLocationRef);
  }

  void _setupLocationRef() {
    if (_vehicleIdController.text.isNotEmpty) {
      setState(() {
        _locationRef = FirebaseDatabase.instance
            .ref('locations/${_vehicleIdController.text}');
      });
    }
  }

  @override
  void dispose() {
    _vehicleIdController.removeListener(_setupLocationRef);
    _vehicleIdController.dispose();
    super.dispose();
  }

  void _startTracking() {
    final vehicleId = _vehicleIdController.text;
    if (vehicleId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle ID tidak boleh kosong!')),
      );
      return;
    }
    FlutterBackgroundService().invoke('setVehicle', {'vehicleId': vehicleId});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Memulai pelacakan untuk $vehicleId')),
    );
  }

  void _stopTracking() {
    final vehicleId = _vehicleIdController.text;
     if (vehicleId.isEmpty) return;
    FlutterBackgroundService().invoke('stopTracking', {'vehicleId': vehicleId});
     ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Menghentikan pelacakan untuk $vehicleId')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _vehicleIdController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle ID',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _startTracking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text('START TRACKING'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _stopTracking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('STOP TRACKING'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text("Live Data from RTDB:", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (_locationRef != null)
                StreamBuilder<DatabaseEvent>(
                  stream: _locationRef!.onValue,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snap.hasData || snap.data!.snapshot.value == null) {
                      return const Text("Menunggu data lokasi...");
                    }
                    if (snap.hasError) {
                      return Text("Error: ${snap.error}");
                    }
                    // Simple way to display the data as a string
                    return Text(
                      snap.data!.snapshot.value.toString(),
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                    );
                  },
                )
              else
                const Text("Masukkan Vehicle ID untuk melihat data."),
            ],
          ),
        ),
      ),
    );
  }
}
