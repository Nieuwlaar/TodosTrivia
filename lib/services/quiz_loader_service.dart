import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/domain.dart';
import '../models/question.dart';
import '../models/subcategory.dart';

class QuizLoaderService {
  List<Domain>? _domainsCache;
  List<Subcategory>? _subcategoriesCache;
  final Map<String, List<Question>> _questionsCache = {};

  Future<List<Domain>> loadDomains() async {
    if (_domainsCache != null) return _domainsCache!;
    final jsonStr = await rootBundle.loadString('assets/data/domains.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _domainsCache = jsonList.map((j) => Domain.fromJson(j)).toList();
    return _domainsCache!;
  }

  Future<List<Subcategory>> loadSubcategories() async {
    if (_subcategoriesCache != null) return _subcategoriesCache!;
    final jsonStr =
        await rootBundle.loadString('assets/data/subcategories.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _subcategoriesCache =
        jsonList.map((j) => Subcategory.fromJson(j)).toList();
    return _subcategoriesCache!;
  }

  Future<List<Subcategory>> subcategoriesForDomain(String domainId) async {
    final all = await loadSubcategories();
    return all.where((s) => s.domainId == domainId).toList();
  }

  /// Loads questions for a (subcategory, level). Returns empty list if the
  /// level's question file does not exist (content not yet authored).
  Future<List<Question>> loadQuestions(
      Subcategory subcategory, int level) async {
    final file = subcategory.questionFileForLevel(level);
    if (_questionsCache.containsKey(file)) return _questionsCache[file]!;
    try {
      final jsonStr = await rootBundle.loadString(file);
      final Map<String, dynamic> data = json.decode(jsonStr);
      final List<dynamic> questionsJson = data['questions'];
      final questions =
          questionsJson.map((q) => Question.fromJson(q)).toList();
      _questionsCache[file] = questions;
      return questions;
    } catch (_) {
      return <Question>[];
    }
  }

  /// Checks whether a level has authored content. Useful for unlock UI.
  Future<bool> hasContent(Subcategory subcategory, int level) async {
    final qs = await loadQuestions(subcategory, level);
    return qs.isNotEmpty;
  }
}
