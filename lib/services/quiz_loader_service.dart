import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/genre.dart';
import '../models/question.dart';

class QuizLoaderService {
  final Map<String, List<Question>> _cache = {};
  List<Genre>? _genresCache;

  Future<List<Genre>> loadGenres() async {
    if (_genresCache != null) return _genresCache!;
    final jsonStr = await rootBundle.loadString('assets/data/genres.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _genresCache = jsonList.map((j) => Genre.fromJson(j)).toList();
    return _genresCache!;
  }

  Future<List<Question>> loadQuestions(String quizFile) async {
    if (_cache.containsKey(quizFile)) return _cache[quizFile]!;
    final jsonStr = await rootBundle.loadString(quizFile);
    final Map<String, dynamic> data = json.decode(jsonStr);
    final List<dynamic> questionsJson = data['questions'];
    final questions =
        questionsJson.map((q) => Question.fromJson(q)).toList();
    _cache[quizFile] = questions;
    return questions;
  }
}
