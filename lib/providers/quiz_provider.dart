import 'package:flutter/material.dart';
import '../config/constants.dart';
import '../models/quiz_session.dart';
import '../models/subcategory.dart';
import '../services/quiz_loader_service.dart';

class QuizProvider extends ChangeNotifier {
  final QuizLoaderService _loader;
  QuizSession? _session;
  PageController? _pageController;
  bool _hasAnswered = false;
  bool _showingResults = false;
  int _currentWager = AppConstants.wagerDefault;

  QuizProvider(this._loader);

  bool get isQuizActive => _session != null;
  QuizSession? get session => _session;
  PageController? get pageController => _pageController;
  bool get hasAnswered => _hasAnswered;
  bool get showingResults => _showingResults;
  int get currentWager => _currentWager;

  Future<void> startQuiz(Subcategory subcategory, int level) async {
    final questions = await _loader.loadQuestions(subcategory, level);
    if (questions.isEmpty) return;
    final shuffled = List.of(questions)..shuffle();
    _session = QuizSession(
      subcategory: subcategory,
      level: level,
      questions: shuffled.take(AppConstants.questionsPerQuiz).toList(),
    );
    _pageController = PageController();
    _hasAnswered = false;
    _showingResults = false;
    _currentWager = AppConstants.wagerDefault;
    notifyListeners();
  }

  void setWager(int wager) {
    if (_hasAnswered) return;
    _currentWager = wager.clamp(
      AppConstants.wagerMin,
      AppConstants.wagerMax,
    );
    notifyListeners();
  }

  bool submitAnswer(int optionIndex) {
    if (_hasAnswered || _session == null) return false;
    _hasAnswered = true;
    final correct =
        _session!.submitAnswer(optionIndex, wager: _currentWager);
    notifyListeners();
    return correct;
  }

  void onPageChanged(int index) {
    if (_session == null) return;
    _session!.currentIndex = index;
    _hasAnswered = false;
    _currentWager = AppConstants.wagerDefault;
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
    _hasAnswered = false;
    notifyListeners();
  }

  void abandonQuiz() => endQuiz();
}
