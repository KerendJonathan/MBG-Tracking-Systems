
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart'; // kIsWeb

import 'firebase_options.dart';
import 'core/di/injection.dart';
import 'services/live_tracking_service.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/dashboard/bloc/tracking_bloc.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/role_gate.dart'; // Import the new gate

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb) {
    FirebaseDatabase.instance.setPersistenceEnabled(true);
  }

  await setupDependencyInjection();
  await initializeTrackingService();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider<TrackingBloc>(
          create: (context) => TrackingBloc(context.read<AuthBloc>()),
        ),
      ],
      child: MaterialApp(
        title: 'MBG Tracking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: Colors.blue.shade700,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade700),
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return const RoleGate(); // <-- USE THE GATE HERE
            } else if (state is AuthUnauthenticated || state is AuthError) {
              return const LoginScreen();
            } else {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
          },
        ),
      ),
    );
  }
}
