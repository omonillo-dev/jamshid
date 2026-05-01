import "package:flutter/material.dart";

import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.service});
  final FirestoreService service;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text("Global Leaderboard"), backgroundColor: Colors.transparent),
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: service.streamLeaderboard(),
        builder: (BuildContext context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<Map<String, dynamic>> rows = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            itemBuilder: (_, int i) {
              final Map<String, dynamic> row = rows[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: i < 3 ? Colors.amber : Colors.white24,
                      child: Text("#${i + 1}", style: const TextStyle(color: Colors.black)),
                    ),
                    title: Text(row["fullName"]?.toString() ?? "-", style: const TextStyle(color: Colors.white)),
                    subtitle: Text(row["category"]?.toString() ?? "", style: const TextStyle(color: Colors.white70)),
                    trailing: Text("${row["score"] ?? 0}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
