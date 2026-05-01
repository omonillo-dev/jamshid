import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../models/app_user.dart";
import "../providers/auth_provider.dart";
import "../widgets/glass_widgets.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _groupCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  UserRole _role = UserRole.student;
  bool _usePassword = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _groupCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final bool invalid = _nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _groupCtrl.text.trim().isEmpty ||
        (_usePassword && _passwordCtrl.text.trim().length < 4);
    if (invalid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Barcha majburiy maydonlarni to'ldiring")),
      );
      return;
    }
    setState(() => _loading = true);
    final bool ok = await context.read<AuthProvider>().loginOrRegister(
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
          groupOrClass: _groupCtrl.text,
          role: _role,
          usePassword: _usePassword,
          password: _passwordCtrl.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      final String message = context.read<AuthProvider>().errorMessage ?? "Kirishda xatolik";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.quiz_rounded, size: 52, color: Colors.white),
                const SizedBox(height: 8),
                const Text(
                  "Quiz Master",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Smart test platformasi",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: "F.I.O"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: "Email"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Telefon raqam"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _groupCtrl,
                  decoration: const InputDecoration(labelText: "Sinf/Guruh"),
                ),
                const SizedBox(height: 14),
                SegmentedButton<UserRole>(
                  style: SegmentedButton.styleFrom(
                    foregroundColor: Colors.white,
                    selectedForegroundColor: Colors.white,
                    selectedBackgroundColor: const Color(0x664E54C8),
                    backgroundColor: Colors.white10,
                  ),
                  segments: const <ButtonSegment<UserRole>>[
                    ButtonSegment<UserRole>(
                      value: UserRole.student,
                      icon: Icon(Icons.school_outlined),
                      label: Text("O'quvchi"),
                    ),
                    ButtonSegment<UserRole>(
                      value: UserRole.teacher,
                      icon: Icon(Icons.menu_book_rounded),
                      label: Text("O'qituvchi"),
                    ),
                  ],
                  selected: <UserRole>{_role},
                  onSelectionChanged: (Set<UserRole> value) {
                    setState(() => _role = value.first);
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  value: _usePassword,
                  activeColor: Colors.white,
                  title: const Text("Parol bilan kirish", style: TextStyle(color: Colors.white)),
                  subtitle: const Text(
                    "Ha bo'lsa keyingi kirishda parol so'raladi",
                    style: TextStyle(color: Colors.white70),
                  ),
                  onChanged: (bool value) => setState(() => _usePassword = value),
                ),
                if (_usePassword) ...<Widget>[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Parol (kamida 4 belgi)"),
                  ),
                ],
                const SizedBox(height: 16),
                GradientActionButton(
                  icon: Icons.login_rounded,
                  text: _loading ? "Tekshirilmoqda..." : "Kirish / Ro'yxatdan o'tish",
                  onPressed: _loading ? null : () => _login(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
