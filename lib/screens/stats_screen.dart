import "package:flutter/material.dart";

import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.service, required this.userId});
  final FirestoreService service;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text("Mening statistikam"), backgroundColor: Colors.transparent),
      child: StreamBuilder<Map<String, dynamic>?>(
        stream: service.streamUserStats(userId),
        builder: (BuildContext context, AsyncSnapshot<Map<String, dynamic>?> snapshot) {
          final Map<String, dynamic> data = snapshot.data ?? <String, dynamic>{};
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _StatRow(label: "Quizlar soni", value: "${data["quizzesTaken"] ?? 0}"),
                    _StatRow(label: "To'g'ri javoblar", value: "${data["correctAnswers"] ?? 0}"),
                    _StatRow(label: "Xato javoblar", value: "${data["wrongAnswers"] ?? 0}"),
                    _StatRow(label: "Jami ball", value: "${data["totalScore"] ?? 0}"),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Text(label, style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
