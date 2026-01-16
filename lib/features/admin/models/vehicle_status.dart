
class VehicleStatus {
  final String vehicleId;
  final String plateNumber;
  final String model;
  final String driverId;

  VehicleStatus({
    required this.vehicleId,
    required this.plateNumber,
    required this.model,
    required this.driverId,
  });

  factory VehicleStatus.fromVehicleSnapshot(String key, Map<dynamic, dynamic> value) {
    return VehicleStatus(
      vehicleId: key,
      plateNumber: value['plateNumber'] ?? 'N/A',
      model: value['model'] ?? 'Unknown Model',
      driverId: value['driverId'] ?? '',
    );
  }
}
