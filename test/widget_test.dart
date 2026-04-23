import 'package:flutter_test/flutter_test.dart';
import 'package:battle_brains/models/question.dart';
import 'package:battle_brains/models/quiz_session.dart';
import 'package:battle_brains/models/genre.dart';
import 'package:battle_brains/models/player_state.dart';
import 'package:battle_brains/models/library_item.dart';
import 'package:flutter/material.dart';

void main() {
  group('Question model', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 'test_001',
        'question': 'What is 2+2?',
        'options': ['3', '4', '5', '6'],
        'correctIndex': 1,
        'explanation': 'Basic math.',
      };
      final q = Question.fromJson(json);
      expect(q.id, 'test_001');
      expect(q.options.length, 4);
      expect(q.correctIndex, 1);
      expect(q.explanation, 'Basic math.');
    });
  });

  group('QuizSession', () {
    late QuizSession session;

    setUp(() {
      session = QuizSession(
        genre: Genre(
          id: 'test',
          name: 'Test',
          description: 'Test genre',
          iconAsset: '',
          quizFile: '',
          color: Colors.blue,
        ),
        questions: List.generate(
          8,
          (i) => Question(
            id: 'q$i',
            question: 'Question $i?',
            options: ['A', 'B', 'C', 'D'],
            correctIndex: 0,
          ),
        ),
      );
    });

    test('starts at index 0 with 0 correct', () {
      expect(session.currentIndex, 0);
      expect(session.correctCount, 0);
      expect(session.isComplete, false);
    });

    test('submitAnswer tracks correct answers', () {
      final result = session.submitAnswer(0); // correct
      expect(result, true);
      expect(session.correctCount, 1);
    });

    test('submitAnswer tracks incorrect answers', () {
      final result = session.submitAnswer(2); // wrong
      expect(result, false);
      expect(session.correctCount, 0);
    });

    test('completes after all questions', () {
      for (int i = 0; i < 8; i++) {
        session.submitAnswer(0);
        session.goToNext();
      }
      expect(session.isComplete, true);
      expect(session.correctCount, 8);
    });
  });

  group('PlayerState', () {
    test('serializes and deserializes', () {
      final state = PlayerState(
        braincoins: 42,
        ownedItemIds: {'item_1', 'item_2'},
        soundEnabled: false,
      );
      final json = state.toJson();
      final restored = PlayerState.fromJson(json);
      expect(restored.braincoins, 42);
      expect(restored.ownedItemIds, contains('item_1'));
      expect(restored.soundEnabled, false);
    });

    test('defaults are sensible', () {
      final state = PlayerState();
      expect(state.braincoins, 0);
      expect(state.ownedItemIds, isEmpty);
      expect(state.soundEnabled, true);
      expect(state.darkMode, false);
    });

    test('genreCompletion returns correct value', () {
      final state = PlayerState(
        genreBestScores: {'science': 6},
      );
      expect(state.genreCompletion('science'), 0.75);
      expect(state.genreCompletion('history'), 0.0);
    });
  });

  group('LibraryItem model', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 'test_item',
        'name': 'Test Item',
        'description': 'A test',
        'category': 'books',
        'price': 15,
        'imageAsset': 'test.png',
        'posX': 0.5,
        'posY': 0.5,
        'width': 0.2,
        'height': 0.1,
        'zIndex': 10,
        'slotId': null,
      };
      final item = LibraryItem.fromJson(json);
      expect(item.id, 'test_item');
      expect(item.category, ItemCategory.books);
      expect(item.price, 15);
      expect(item.slotId, isNull);
    });
  });
}
