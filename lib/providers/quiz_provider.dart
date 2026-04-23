import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/genre.dart';
import '../models/quiz_session.dart';
import '../services/quiz_loader_service.dart';

class QuizProvider extends ChangeNotifier {
  final QuizLoaderService _loader;
  QuizSession? _session;
  PageController? _pageController;
  bool _hasAnswered = false;
  bool _showingResults = false;

  QuizProvider(this._loader);

  bool get isQuizActive => _session != null;
  QuizSession? get session => _session;
  PageController? get pageController => _pageController;
  bool get hasAnswered => _hasAnswered;
  bool get showingResults => _showingResults;

  Future<void> startQuiz(Genre genre) async {
    final questions = await _loader.loadQuestions(genre.quizFile);
    final shuffled = List.of(questions)..shuffle();
    _session = QuizSession(
      genre: genre,
      questions: shuffled.take(AppConstants.questionsPerQuiz).toList(),
    );
    _pageController = PageController();
    _hasAnswered = false;
    _showingResults = false;
    notifyListeners();
  }

  bool submitAnswer(int optionIndex) {
    if (_hasAnswered || _session == null) return false;
    _hasAnswered = true;
    final correct = _session!.submitAnswer(optionIndex);
    notifyListeners();
    return correct;
  }

  void onPageChanged(int index) {
    if (_session == null) return;
    _session!.currentIndex = index;
    _hasAnswered = false;
    if (index >= _session!.questions.length) {
      _showingResults = true;
    }
    notifyListeners();
  }

  void endQuiz() {
    _session = null;
    _pageController?.dispose();
    _pageController = null;
    _showingResults = false;
    notifyListeners();
  }

  void abandonQuiz() => endQuiz();
}
