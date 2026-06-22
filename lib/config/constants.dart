class AppConstants {
  static const int questionsPerQuiz = 10;
  static const int xpPerCorrect = 100;

  // Certainty wager range (per slide 4 & 9 of the design PPT).
  static const int wagerMin = 10;
  static const int wagerMax = 50;
  static const int wagerDefault = 20;

  // Level progression: unlock next level after a score of this many / 10.
  static const int levelUnlockThreshold = 7;
  static const int maxLevel = 4;

  static const Duration answerFeedbackDuration = Duration(milliseconds: 700);
  static const Duration pageTransitionDuration = Duration(milliseconds: 400);
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 12.0;
}
