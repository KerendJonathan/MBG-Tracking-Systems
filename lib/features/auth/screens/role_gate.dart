
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';
import '../models/user_model.dart';
import '../../dashboard/screens/dashboard_screen.dart'; // Driver Dashboard
import '../../admin/screens/admin_dashboard_screen.dart'; // Admin Dashboard

class RoleGate extends StatelessWidget {
  const RoleGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          if (state.user.role == UserRole.admin) {
            return const AdminDashboardScreen();
          } else if (state.user.role == UserRole.driver) {
            return const DashboardScreen(); // The existing driver dashboard
          }
        }
        // While checking or if role is unknown, show loading
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
