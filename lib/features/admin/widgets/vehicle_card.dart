
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/vehicle_status.dart';

class VehicleCard extends StatelessWidget {
  final VehicleStatus vehicle;
  final VoidCallback onTap;

  const VehicleCard({super.key, required this.vehicle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final presenceRef = FirebaseDatabase.instance.ref('presence/${vehicle.vehicleId}');
    final locationRef = FirebaseDatabase.instance.ref('locations/${vehicle.vehicleId}');
    final userRef = FirebaseDatabase.instance.ref('users/${vehicle.driverId}');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Presence Indicator
              StreamBuilder( 
                stream: presenceRef.child('online').onValue,
                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                  final isOnline = snapshot.data?.snapshot.value == true;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        Icons.circle,
                        color: isOnline ? Colors.green : Colors.grey,
                        size: 16,
                      ),
                      Text(isOnline ? 'ONLINE' : 'OFFLINE', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  );
                },
              ),
              const Spacer(),
              // Vehicle Info
              Text(vehicle.model, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis),
              Text(vehicle.plateNumber, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              // Driver Name
              StreamBuilder(
                stream: userRef.child('name').onValue,
                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                  final name = snapshot.data?.snapshot.value as String? ?? 'N/A';
                  return Text(name, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis);
                },
              ),
               const Spacer(),
              // Battery Level
              StreamBuilder(
                stream: locationRef.child('phone_battery').onValue,
                builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                   final batteryLevel = snapshot.data?.snapshot.value as int? ?? 0;
                   return Row(
                     children: [
                       Icon(Icons.battery_std, size: 16, color: batteryLevel < 20 ? Colors.red : Colors.grey),
                       const SizedBox(width: 4),
                       Text('$batteryLevel%'),
                     ],
                   );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
