import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../providers/auth_provider.dart";
import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.service});
  final FirestoreService service;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _groupCtrl = TextEditingController();
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user != null && _nameCtrl.text.isEmpty) {
      _nameCtrl.text = user.fullName;
      _emailCtrl.text = user.email;
      _phoneCtrl.text = user.phone;
      _groupCtrl.text = user.groupOrClass;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _groupCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;
    setState(() => _saving = true);
    await widget.service.updateUserProfile(
      userId: user.id,
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      groupOrClass: _groupCtrl.text.trim(),
    );
    await auth.updateLocalProfile(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      groupOrClass: _groupCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil ma'lumotlari yangilandi")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return GradientScaffold(
      appBar: AppBar(
        title: const Text("Shaxsiy profil"),
        backgroundColor: Colors.transparent,
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text("Profil ma'lumotlari", style: TextStyle(color: Colors.white, fontSize: 20)),
                const SizedBox(height: 12),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: "F.I.O")),
                const SizedBox(height: 10),
                TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 10),
                TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: "Telefon")),
                const SizedBox(height: 10),
                TextField(controller: _groupCtrl, decoration: const InputDecoration(labelText: "Sinf/Guruh")),
                const SizedBox(height: 14),
                GradientActionButton(
                  icon: Icons.save_alt_rounded,
                  text: _saving ? "Saqlanmoqda..." : "O'zgarishlarni saqlash",
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
