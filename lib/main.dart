import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart'; // kDebugMode, kIsWeb

import 'firebase_options.dart';
import 'core/di/injection.dart';
import 'services/auth_service.dart';
import 'services/offline_storage_service.dart';
import 'services/background_service.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Optional: RTDB offline cache (mobile only)
  if (!kIsWeb) {
    FirebaseDatabase.instance.setPersistenceEnabled(true);
  }

  await setupDependencyInjection();

  await getIt<OfflineStorageService>().init();

  await BackgroundService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AuthBloc(getIt<AuthService>())..add(AuthCheckRequested()),
      child: MaterialApp(
        title: 'MBG Tracking',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
        ),

        // ✅ Tambahan kecil: route untuk RTDB test
        routes: {'/rtdb-test': (_) => const RtdbTestPage()},

        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            Widget screen;

            if (state is AuthAuthenticated) {
              screen = const DashboardScreen();
            } else if (state is AuthUnauthenticated || state is AuthError) {
              screen = const LoginScreen();
            } else {
              screen = const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // ✅ Tambahan kecil: wrapper tombol debug (tidak mengubah screen utama)
            return DebugWrapper(child: screen);
          },
        ),
      ),
    );
  }
}

/// Tombol kecil pojok kanan bawah (muncul hanya saat debug mode)
class DebugWrapper extends StatelessWidget {
  final Widget child;
  const DebugWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;

    return Stack(
      children: [
        child,
        Positioned(
          right: 12,
          bottom: 12,
          child: FloatingActionButton.small(
            heroTag: 'rtdb-debug',
            onPressed: () => Navigator.of(context).pushNamed('/rtdb-test'),
            child: const Icon(Icons.bug_report),
          ),
        ),
      ],
    );
  }
}

class RtdbTestPage extends StatelessWidget {
  const RtdbTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref('test');

    return Scaffold(
      appBar: AppBar(title: const Text('RTDB Test')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                await ref.set({"hello": "world", "ts": ServerValue.timestamp});
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Berhasil tulis ke /test")),
                  );
                }
              },
              child: const Text("TULIS DATA TEST"),
            ),
            const SizedBox(height: 16),
            const Text("Listener realtime (/test):"),
            const SizedBox(height: 8),
            StreamBuilder<DatabaseEvent>(
              stream: ref.onValue,
              builder: (context, snap) {
                if (!snap.hasData) return const Text("Menunggu data...");
                return Text(
                  snap.data!.snapshot.value.toString(),
                  style: const TextStyle(fontSize: 14),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
