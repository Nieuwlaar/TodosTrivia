import 'genre.dart';
import 'question.dart';

class QuizSession {
  final Genre genre;
  final List<Question> questions;
  int currentIndex;
  final Map<int, int?> answers;
  int correctCount;

  QuizSession({
    required this.genre,
    required this.questions,
  })  : currentIndex = 0,
        answers = {},
        correctCount = 0;

  bool get isComplete => currentIndex >= questions.length;
  Question get currentQuestion => questions[currentIndex];

  bool submitAnswer(int optionIndex) {
    answers[currentIndex] = optionIndex;
    final correct = optionIndex == questions[currentIndex].correctIndex;
    if (correct) correctCount++;
    return correct;
  }

  void goToNext() => currentIndex++;
}
