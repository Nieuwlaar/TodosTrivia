class Question {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final String? deepDive;
  final int level;
  final String? subcategoryId;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.deepDive,
    this.level = 1,
    this.subcategoryId,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String?,
      deepDive: json['deepDive'] as String?,
      level: json['level'] as int? ?? 1,
      subcategoryId: json['subcategoryId'] as String?,
    );
  }
}
