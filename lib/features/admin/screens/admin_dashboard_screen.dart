
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../models/vehicle_status.dart';
import '../widgets/vehicle_card.dart';
import 'admin_track_detail_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // Define the stream as a state variable
  late Stream<DatabaseEvent> _vehicleStream;

  @override
  void initState() {
    super.initState();
    // Initialize the stream only once
    _vehicleStream = FirebaseDatabase.instance.ref().child('vehicles').onValue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthBloc>().add(AuthSignOutRequested()),
          )
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _vehicleStream, // Use the state variable here
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(child: Text('No vehicles found.'));
          }

          final vehiclesData = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final vehicleList = vehiclesData.entries.map((e) => VehicleStatus.fromVehicleSnapshot(e.key, e.value)).toList();

          if (vehicleList.isEmpty) {
            return const Center(child: Text('No vehicles configured.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              childAspectRatio: 0.8,
            ),
            itemCount: vehicleList.length,
            itemBuilder: (context, index) {
              final vehicle = vehicleList[index];
              return VehicleCard(
                vehicle: vehicle,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminTrackDetailScreen(vehicleId: vehicle.vehicleId),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
