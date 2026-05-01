import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../models/app_user.dart";
import "../providers/auth_provider.dart";
import "../services/firestore_service.dart";
import "../services/question_seed_service.dart";
import "../widgets/glass_widgets.dart";
import "admin_panel_screen.dart";
import "leaderboard_screen.dart";
import "login_screen.dart";
import "profile_screen.dart";
import "quiz_screen.dart";
import "stats_screen.dart";
import "teacher_edit_screen.dart";

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final AppUser? user = auth.user;
    if (user == null) {
      return const LoginScreen();
    }
    return HomeScreen(user: user);
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});
  final AppUser user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _seeding = false;

  Future<void> _seed(BuildContext context) async {
    setState(() => _seeding = true);
    await context.read<FirestoreService>().seedQuestionsIfEmpty();
    if (mounted) setState(() => _seeding = false);
  }

  @override
  Widget build(BuildContext context) {
    final FirestoreService db = context.read<FirestoreService>();
    return GradientScaffold(
      appBar: AppBar(
        title: Text("Quiz Master - ${widget.user.fullName}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: <Widget>[
          IconButton(
            onPressed: () => context.read<AuthProvider>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: <Widget>[
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.user.role == UserRole.teacher
                              ? "O'qituvchi paneli"
                              : "O'quvchi paneli",
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "6 ta kategoriya: Matematika, Tarix, Fizika, Geografiya, Ona tili, Ingliz tili",
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Email: ${widget.user.email} | Guruh: ${widget.user.groupOrClass}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  GradientActionButton(
                    icon: Icons.cloud_upload_rounded,
                    onPressed: _seeding ? null : () => _seed(context),
                    text: _seeding ? "Yuklanmoqda..." : "360 ta seed savolni Firebase'ga yuklash",
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (widget.user.role == UserRole.teacher)
              ...QuestionSeedService.categories.map((String category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: ListTile(
                      title: Text(
                        "$category - savol qo'shish",
                        style: const TextStyle(color: Colors.white),
                      ),
                        subtitle: const Text(
                          "Savol yaratish va yangilash",
                          style: TextStyle(color: Colors.white70),
                        ),
                      trailing: const Icon(Icons.edit, color: Colors.white),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => TeacherEditScreen(category: category),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            if (widget.user.role == UserRole.student)
              ...QuestionSeedService.categories.map((String category) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: ListTile(
                      title: Text(category, style: const TextStyle(color: Colors.white)),
                        subtitle: const Text("Quiz boshlash (20 savol)", style: TextStyle(color: Colors.white70)),
                      trailing: const Icon(Icons.play_arrow, color: Colors.white),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => QuizScreen(category: category, service: db, user: widget.user),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 10),
            GlassCard(
              child: ListTile(
                title: const Text("Global Leaderboard", style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.emoji_events, color: Colors.amber),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => LeaderboardScreen(service: db)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              child: ListTile(
                title: const Text("Shaxsiy profil", style: TextStyle(color: Colors.white)),
                subtitle: const Text("Ma'lumotlarni ko'rish va tahrirlash", style: TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.person_rounded, color: Colors.lightBlueAccent),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => ProfileScreen(service: db)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              child: ListTile(
                title: const Text("Mening statistikam", style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.query_stats, color: Colors.greenAccent),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => StatsScreen(service: db, userId: widget.user.id),
                  ),
                ),
              ),
            ),
            if (widget.user.role == UserRole.teacher) ...<Widget>[
              const SizedBox(height: 10),
              GlassCard(
                child: ListTile(
                  title: const Text("Admin panel", style: TextStyle(color: Colors.white)),
                  subtitle: const Text("Foydalanuvchilar ro'yxati", style: TextStyle(color: Colors.white70)),
                  trailing: const Icon(Icons.admin_panel_settings_rounded, color: Colors.orangeAccent),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => AdminPanelScreen(service: db)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
