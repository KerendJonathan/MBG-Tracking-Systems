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
      final ref = _realtimeDb.ref('locations/$vehicleId');
      await ref.set({
        'lat': log.lat,
        'lng': log.lng,
        'speed': log.speed,
        'heading': log.heading,
        'batteryLevel': log.batteryLevel,
        'timestamp': log.timestamp.toIso8601String(),
        'lastSeen': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to send location: $e');
    }
  }

  Future<void> saveGPSLogHistory(GPSLogModel log) async {
    try {
      final ref = _realtimeDb.ref('gps_logs/${log.shipmentId}/${log.id}');
      await ref.set(log.toJson());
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
        return PackageDetailModel.fromJson(query.docs.first.data());
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get package: $e');
    }
  }

  Future<void> updatePackageScanStatus(String packageId, bool scanStatus) async {
    try {
      await _firestore.collection('packages').doc(packageId).update({
        'scanStatus': scanStatus,
      });
    } catch (e) {
      throw Exception('Failed to update package scan status: $e');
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
