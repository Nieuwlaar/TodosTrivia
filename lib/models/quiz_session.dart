import 'question.dart';
import 'subcategory.dart';

class QuizSession {
  final Subcategory subcategory;
  final int level;
  final List<Question> questions;
  int currentIndex;
  final Map<int, int?> answers;
  final Map<int, int> wagers; // question index -> wager coins
  int correctCount;
  int coinsEarned;
  int xpEarned;

  QuizSession({
    required this.subcategory,
    required this.level,
    required this.questions,
  })  : currentIndex = 0,
        answers = {},
        wagers = {},
        correctCount = 0,
        coinsEarned = 0,
        xpEarned = 0;

  bool get isComplete => currentIndex >= questions.length;
  Question get currentQuestion => questions[currentIndex];
  int get totalQuestions => questions.length;

  /// Records an answer. Returns true if correct.
  /// On correct: player gains `wager` coins. On wrong: loses `wager` coins.
  bool submitAnswer(int optionIndex, {int wager = 10}) {
    answers[currentIndex] = optionIndex;
    wagers[currentIndex] = wager;
    final correct = optionIndex == questions[currentIndex].correctIndex;
    if (correct) {
      correctCount++;
      coinsEarned += wager;
      xpEarned += 100;
    } else {
      coinsEarned -= wager;
    }
    return correct;
  }

  void goToNext() => currentIndex++;
}
