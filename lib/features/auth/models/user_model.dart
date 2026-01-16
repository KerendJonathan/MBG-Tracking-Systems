
import 'package:firebase_auth/firebase_auth.dart' as fba;

enum UserRole { admin, driver, unknown }

class UserModel {
  final String uid;
  final String? email;
  final String? name;
  final UserRole role;

  const UserModel({
    required this.uid,
    this.email,
    this.name,
    this.role = UserRole.unknown,
  });

  factory UserModel.fromFirebaseAuth(fba.User user, {String? name, UserRole? role}) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      name: name ?? user.displayName,
      role: role ?? UserRole.unknown,
    );
  }

  UserModel copyWith({
    String? name,
    UserRole? role,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }

  static const empty = UserModel(uid: '');

  bool get isEmpty => this == UserModel.empty;
  bool get isNotEmpty => this != UserModel.empty;
}
