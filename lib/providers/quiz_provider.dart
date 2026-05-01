import "dart:async";

import "package:flutter/foundation.dart";

import "../models/question.dart";

class QuizProvider extends ChangeNotifier {
  List<Question> _questions = <Question>[];
  int _index = 0;
  int _score = 0;
  int _correct = 0;
  int _wrong = 0;
  int _secondsLeft = 30;
  Timer? _timer;
  final Map<String, int> _selected = <String, int>{};

  List<Question> get questions => _questions;
  int get index => _index;
  int get score => _score;
  int get correct => _correct;
  int get wrong => _wrong;
  int get secondsLeft => _secondsLeft;
  bool get finished => _index >= _questions.length;
  Question? get current => finished ? null : _questions[_index];

  void start(List<Question> items) {
    _timer?.cancel();
    _questions = items;
    _index = 0;
    _score = 0;
    _correct = 0;
    _wrong = 0;
    _secondsLeft = 30;
    _selected.clear();
    _startTimer();
    notifyListeners();
  }

  void answer(int optionIndex) {
    final Question? q = current;
    if (q == null || _selected.containsKey(q.id)) {
      return;
    }
    _selected[q.id] = optionIndex;
    if (optionIndex == q.correctAnswerIndex) {
      _correct++;
      _score += 10;
    } else {
      _wrong++;
    }
    _next();
  }

  void _next() {
    _index++;
    if (finished) {
      _timer?.cancel();
    } else {
      _secondsLeft = 30;
    }
    notifyListeners();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (finished) {
        timer.cancel();
        return;
      }
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _wrong++;
        _next();
      } else {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
