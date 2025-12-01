import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/permission_service.dart';
import '../../services/location_service.dart';
import '../../services/offline_storage_service.dart';
import '../../services/firebase_service.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // Firebase instances
  getIt.registerLazySingleton(() => FirebaseAuth.instance);
  getIt.registerLazySingleton(() => FirebaseDatabase.instance);
  getIt.registerLazySingleton(() => FirebaseFirestore.instance);

  // Services
  getIt.registerLazySingleton(() => AuthService(getIt()));
  getIt.registerLazySingleton(() => PermissionService());
  getIt.registerLazySingleton(() => OfflineStorageService());
  getIt.registerLazySingleton(() => FirebaseService(getIt(), getIt()));
  getIt.registerLazySingleton(() => LocationService(getIt(), getIt()));
}
