import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/gps_log_model.dart';
import '../models/user_model.dart';
import '../models/incident_model.dart';
import '../models/shipment_model.dart';
import '../models/package_detail_model.dart';

class FirebaseService {
  final FirebaseDatabase _realtimeDb;
  final FirebaseFirestore _firestore;

  FirebaseService(this._realtimeDb, this._firestore);

  // Realtime Database - GPS Location Tracking
  Future<void> sendLocationUpdate(String vehicleId, GPSLogModel log) async {
    try {
      final now = DateTime.now().toUtc();
      final unixTimestamp = (now.millisecondsSinceEpoch / 1000).round();
      final speedKmh = double.parse((log.speed * 3.6).toStringAsFixed(1));
      final heading = double.parse(log.heading.toStringAsFixed(1));
      final ref = _realtimeDb.ref('locations/$vehicleId');
      await ref.set({
        'status': 'ON_ROUTE',
        'lat': log.lat,
        'lon': log.lng,
        'speed_kmh': speedKmh,
        'heading': heading,
        'phone_battery': log.batteryLevel,
        'ts': unixTimestamp,
        'lastSeen': unixTimestamp,
      });

      await _realtimeDb.ref('presence/$vehicleId').set({
        'online': true,
        'ts': unixTimestamp,
      });
    } catch (e) {
      throw Exception('Failed to send location: $e');
    }
  }

  Future<void> saveGPSLogHistory(GPSLogModel log) async {
    try {
      final speedKmh = double.parse((log.speed * 3.6).toStringAsFixed(1));
      final ref = _realtimeDb.ref('trips/${log.shipmentId}/logs/${log.id}');
      await ref.set({
        'timestamp': log.timestamp.toUtc().toIso8601String(),
        'coordinates': {
          'latitude': log.lat,
          'longitude': log.lng,
        },
        'speed': {
          'metersPerSecond': log.speed,
          'kilometersPerHour': speedKmh,
        },
        'heading': log.heading,
        'battery': log.batteryLevel,
      });
    } catch (e) {
      throw Exception('Failed to save GPS log: $e');
    }
  }

  // Firestore - User Management
  Future<void> createUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.id).set(user.toJson());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Shipment Management
  Future<ShipmentModel?> getActiveShipment(String driverId) async {
    try {
      final query = await _firestore
          .collection('shipments')
          .where('driverId', isEqualTo: driverId)
          .where('status', whereIn: ['ON_ROUTE', 'ARRIVED'])
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return ShipmentModel.fromJson(query.docs.first.data());
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get active shipment: $e');
    }
  }

  Future<void> updateShipmentStatus(String shipmentId, ShipmentStatus status) async {
    try {
      await _firestore.collection('shipments').doc(shipmentId).update({
        'status': status.name.toUpperCase(),
        if (status == ShipmentStatus.done) 'arrivalTime': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update shipment status: $e');
    }
  }

  // Package Management
  Future<PackageDetailModel?> getPackageByQrCode(String qrCode) async {
    try {
      final query = await _firestore
          .collection('packages')
          .where('uniqueQrCode', isEqualTo: qrCode)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return PackageDetailModel.fromJson({
          ...doc.data(),
          'id': doc.id,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get package: $e');
    }
  }

  Future<void> updatePackageScanStatus(
    String packageId,
    bool scanStatus, {
    String? scannedByDriverId,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      await _firestore.collection('packages').doc(packageId).update({
        'scanStatus': scanStatus,
        'status': scanStatus ? 'SCANNED' : 'PENDING',
        'scannedAt': scanStatus ? now : null,
        if (scannedByDriverId != null) 'scannedByDriverId': scannedByDriverId,
        'updatedAt': now,
      });
    } catch (e) {
      throw Exception('Failed to update package scan status: $e');
    }
  }

  Future<void> logPackageScan({
    required String packageId,
    required String driverId,
    String? vehicleId,
    double? lat,
    double? lon,
    int? batteryLevel,
  }) async {
    try {
      final scanId = DateTime.now().millisecondsSinceEpoch.toString();
      final data = <String, Object?>{
        'timestamp': DateTime.now().toUtc(),
        'driverId': driverId,
      };
      if (vehicleId != null) {
        data['vehicleId'] = vehicleId;
      }
      if (lat != null) {
        data['lat'] = lat;
      }
      if (lon != null) {
        data['lon'] = lon;
      }
      if (batteryLevel != null) {
        data['battery'] = batteryLevel;
      }
      await _firestore
          .collection('packages')
          .doc(packageId)
          .collection('scans')
          .doc(scanId)
          .set(data);
    } catch (e) {
      throw Exception('Failed to log package scan: $e');
    }
  }

  // Incident Management
  Future<void> createIncident(IncidentModel incident) async {
    try {
      await _firestore.collection('incidents').doc(incident.id).set(incident.toJson());
    } catch (e) {
      throw Exception('Failed to create incident: $e');
    }
  }

  Stream<List<IncidentModel>> getIncidentsStream(String driverId) {
    return _firestore
        .collection('incidents')
        .where('driverId', isEqualTo: driverId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IncidentModel.fromJson(doc.data()))
            .toList());
  }
}
