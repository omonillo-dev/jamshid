import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../models/question.dart";
import "../providers/auth_provider.dart";
import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";

class TeacherEditScreen extends StatefulWidget {
  const TeacherEditScreen({super.key, required this.category});
  final String category;

  @override
  State<TeacherEditScreen> createState() => _TeacherEditScreenState();
}

class _TeacherEditScreenState extends State<TeacherEditScreen> {
  final TextEditingController _qCtrl = TextEditingController();
  final List<TextEditingController> _options = List<TextEditingController>.generate(
    4,
    (_) => TextEditingController(),
  );
  int _correctIndex = 0;

  @override
  void dispose() {
    _qCtrl.dispose();
    for (final TextEditingController c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveQuestion() async {
    final List<String> prepared = _options.map((TextEditingController c) => c.text.trim()).toList();
    final bool invalid = _qCtrl.text.trim().isEmpty || prepared.any((String element) => element.isEmpty);
    if (invalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Savol va barcha variantlarni to'ldiring")),
      );
      return;
    }

    final String id = DateTime.now().millisecondsSinceEpoch.toString();
    await context.read<FirestoreService>().upsertQuestion(
          Question(
            id: "${widget.category}_$id",
            category: widget.category,
            text: _qCtrl.text.trim(),
            options: prepared,
            correctAnswerIndex: _correctIndex,
            createdBy: context.read<AuthProvider>().user?.id ?? "teacher",
          ),
        );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: Text("${widget.category} - Savol qo'shish"),
        backgroundColor: Colors.transparent,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: GlassCard(
          child: ListView(
            children: <Widget>[
              const Text("Yangi savol", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(controller: _qCtrl, decoration: const InputDecoration(labelText: "Savol matni")),
              const SizedBox(height: 12),
              for (int i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    controller: _options[i],
                    decoration: InputDecoration(labelText: "Variant ${i + 1}"),
                  ),
                ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _correctIndex,
                decoration: const InputDecoration(labelText: "To'g'ri javob"),
                items: List<DropdownMenuItem<int>>.generate(
                  4,
                  (int i) => DropdownMenuItem<int>(value: i, child: Text("${i + 1}-variant")),
                ),
                onChanged: (int? value) => setState(() => _correctIndex = value ?? 0),
              ),
              const SizedBox(height: 14),
              GradientActionButton(
                icon: Icons.save,
                text: "Saqlash",
                onPressed: _saveQuestion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
