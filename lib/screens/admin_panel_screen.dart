import "package:flutter/material.dart";

import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key, required this.service});

  final FirestoreService service;

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: const Text("Admin Panel"),
        backgroundColor: Colors.transparent,
      ),
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: service.streamUsers(),
        builder: (BuildContext context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<Map<String, dynamic>> users = snapshot.data!;
          if (users.isEmpty) {
            return const Center(child: Text("Foydalanuvchilar topilmadi"));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (_, int index) {
              final Map<String, dynamic> user = users[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Text(
                        ((user["fullName"]?.toString() ?? "?").isNotEmpty
                                ? (user["fullName"]?.toString() ?? "?")[0]
                                : "?")
                            .toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      user["fullName"]?.toString() ?? "-",
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      "${user["email"] ?? "-"}\nRol: ${user["role"] ?? "-"}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      user["groupOrClass"]?.toString() ?? "-",
                      style: const TextStyle(color: Colors.white),
                    ),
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
