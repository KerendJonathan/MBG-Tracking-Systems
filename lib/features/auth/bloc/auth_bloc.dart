
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as fba;
import 'package:firebase_database/firebase_database.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../models/user_model.dart';
import '../../../services/auth_service.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final _db = FirebaseDatabase.instance.ref();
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
        // Fetch user role and name from Realtime Database
        final roleSnapshot = await _db.child('roles/${fbaUser.uid}/role').get();
        final nameSnapshot = await _db.child('users/${fbaUser.uid}/name').get();

        final roleString = roleSnapshot.value as String?;
        final userName = nameSnapshot.value as String?;

        final userRole = roleString == 'admin' ? UserRole.admin : UserRole.driver;

        final userModel = UserModel.fromFirebaseAuth(
          fbaUser,
          name: userName,
          role: userRole,
        );

        emit(AuthAuthenticated(userModel));
      } catch (e) {
        emit(AuthError("Failed to fetch user role: ${e.toString()}"));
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
