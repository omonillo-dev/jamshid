import "package:flutter/material.dart";

import "../models/app_user.dart";
import "../models/question.dart";
import "../providers/quiz_provider.dart";
import "../services/firestore_service.dart";
import "../widgets/glass_widgets.dart";
import "result_screen.dart";

class QuizScreen extends StatelessWidget {
  const QuizScreen({
    super.key,
    required this.category,
    required this.service,
    required this.user,
  });

  final String category;
  final FirestoreService service;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Question>>(
      stream: service.streamQuestionsByCategory(category),
      builder: (BuildContext context, AsyncSnapshot<List<Question>> snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final List<Question> questions = snapshot.data!.take(20).toList();
        if (questions.isEmpty) {
          return const Scaffold(body: Center(child: Text("Savollar topilmadi")));
        }
        return QuizRuntimeScreen(category: category, user: user, questions: questions, service: service);
      },
    );
  }
}

class QuizRuntimeScreen extends StatefulWidget {
  const QuizRuntimeScreen({
    super.key,
    required this.category,
    required this.user,
    required this.questions,
    required this.service,
  });

  final String category;
  final AppUser user;
  final List<Question> questions;
  final FirestoreService service;

  @override
  State<QuizRuntimeScreen> createState() => _QuizRuntimeScreenState();
}

class _QuizRuntimeScreenState extends State<QuizRuntimeScreen> {
  final QuizProvider _quiz = QuizProvider();
  bool _resultSubmitted = false;

  @override
  void initState() {
    super.initState();
    _quiz.start(widget.questions);
    _quiz.addListener(_onQuizStateChanged);
  }

  Future<void> _onQuizStateChanged() async {
    if (!_quiz.finished || _resultSubmitted) return;
    _resultSubmitted = true;
    await widget.service.submitResult(
      userId: widget.user.id,
      fullName: widget.user.fullName,
      category: widget.category,
      score: _quiz.score,
      total: widget.questions.length,
      correct: _quiz.correct,
      wrong: _quiz.wrong,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          score: _quiz.score,
          total: widget.questions.length,
          correct: _quiz.correct,
          wrong: _quiz.wrong,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _quiz.removeListener(_onQuizStateChanged);
    _quiz.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _quiz,
      builder: (BuildContext context, _) {
        final Question? q = _quiz.current;
        if (q == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return GradientScaffold(
          appBar: AppBar(
            title: Text("${widget.category} | ${_quiz.index + 1}/${widget.questions.length}"),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 1, end: _quiz.secondsLeft / 30),
                    duration: const Duration(milliseconds: 350),
                    builder: (_, double value, __) => LinearProgressIndicator(
                      value: value,
                      minHeight: 9,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text("Qolgan vaqt: ${_quiz.secondsLeft} s", style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                GlassCard(
                  child: Text(q.text, style: const TextStyle(fontSize: 21, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: q.options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, int i) {
                      return GlassCard(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white.withOpacity(0.18),
                            child: Text("${i + 1}", style: const TextStyle(color: Colors.white)),
                          ),
                          title: Text(q.options[i], style: const TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.white70),
                          onTap: () => _quiz.answer(i),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
