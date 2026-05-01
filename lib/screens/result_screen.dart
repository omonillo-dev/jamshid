import "package:flutter/material.dart";

import "../widgets/glass_widgets.dart";

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.correct,
    required this.wrong,
  });

  final int score;
  final int total;
  final int correct;
  final int wrong;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text("Natija"), backgroundColor: Colors.transparent),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.emoji_events, size: 54, color: Colors.amber),
                const SizedBox(height: 12),
                Text("Ball: $score", style: const TextStyle(fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _ResultChip(label: "To'g'ri", value: "$correct", color: Colors.greenAccent),
                const SizedBox(height: 8),
                _ResultChip(label: "Xato", value: "$wrong", color: Colors.redAccent),
                const SizedBox(height: 8),
                _ResultChip(label: "Jami", value: "$total", color: Colors.white70),
                const SizedBox(height: 16),
                GradientActionButton(
                  icon: Icons.home_rounded,
                  text: "Bosh sahifa",
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: <Widget>[
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
