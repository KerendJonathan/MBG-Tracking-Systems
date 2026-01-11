import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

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
              },
              child: const Text("TULIS DATA TEST"),
            ),
            const SizedBox(height: 16),
            StreamBuilder<DatabaseEvent>(
              stream: ref.onValue,
              builder: (context, snap) {
                if (!snap.hasData) return const Text("Menunggu data...");
                return Text(snap.data!.snapshot.value.toString());
              },
            ),
          ],
        ),
      ),
    );
  }
}
