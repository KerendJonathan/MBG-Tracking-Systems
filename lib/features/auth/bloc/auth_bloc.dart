
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as fba;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../models/user_model.dart';
import '../../../services/auth_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<fba.User?>? _userSubscription;

  AuthBloc(this._authService)
      : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<_AuthUserChanged>(_onUserChanged);
  }

  void _onAuthCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) {
    _userSubscription?.cancel();
    // Corrected to use the authStateChanges stream from AuthService
    _userSubscription = _authService.authStateChanges.listen((user) {
      add(_AuthUserChanged(user));
    });
  }

  Future<void> _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) async {
    final fbaUser = event.user;
    if (fbaUser != null) {
      try {
        String? userName;
        UserRole userRole = UserRole.unknown;

        try {
          final doc = await _firestore.collection('users').doc(fbaUser.uid).get();
          if (doc.exists) {
            final data = doc.data();
            if (data != null) {
              userName = (data['fullName'] as String?) ?? (data['name'] as String?);
              userRole = _parseRole(data['role']);
            }
          }
        } catch (_) {}

        if (userRole == UserRole.unknown) {
          userRole = UserRole.driver;
        }

        userName ??= fbaUser.displayName ?? _fallbackNameFromEmail(fbaUser.email);

        final userModel = UserModel.fromFirebaseAuth(
          fbaUser,
          name: userName,
          role: userRole,
        );

        emit(AuthAuthenticated(userModel));
      } catch (e) {
        emit(AuthError("Failed to fetch user profile: ${e.toString()}"));
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignInRequested(AuthSignInRequested event, Emitter<AuthState> emit) async {
    try {
      await _authService.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
      // The _userSubscription will automatically handle the state change
    } on fba.FirebaseAuthException catch (e) {
      emit(AuthError(e.message ?? 'Login failed'));
    }
  }

  Future<void> _onSignOutRequested(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _authService.signOut();
    emit(AuthUnauthenticated());
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}

// Internal event for user changes
class _AuthUserChanged extends AuthEvent {
  final fba.User? user;
  const _AuthUserChanged(this.user);
}

UserRole _parseRole(Object? value) {
  final role = value?.toString().toLowerCase();
  if (role == 'admin') return UserRole.admin;
  if (role == 'driver') return UserRole.driver;
  return UserRole.unknown;
}

String _fallbackNameFromEmail(String? email) {
  if (email == null || email.isEmpty) return 'User';
  final name = email.split('@').first;
  if (name.isEmpty) return 'User';
  return name[0].toUpperCase() + name.substring(1);
}
