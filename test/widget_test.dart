import 'package:flutter_test/flutter_test.dart';
import 'package:todos_trivia/models/question.dart';
import 'package:todos_trivia/models/quiz_session.dart';
import 'package:todos_trivia/models/subcategory.dart';
import 'package:todos_trivia/models/player_state.dart';
import 'package:todos_trivia/models/library_item.dart';

void main() {
  group('Question model', () {
    test('parses from JSON correctly', () {
      final json = {
        'id': 'test_001',
        'question': 'What is 2+2?',
        'options': ['3', '4', '5', '6'],
        'correctIndex': 1,
        'explanation': 'Basic math.',
        'deepDive': 'Extended answer.',
        'level': 2,
        'subcategoryId': 'science_basics',
      };
      final q = Question.fromJson(json);
      expect(q.id, 'test_001');
      expect(q.options.length, 4);
      expect(q.correctIndex, 1);
      expect(q.level, 2);
      expect(q.deepDive, 'Extended answer.');
    });

    test('defaults level to 1 when absent', () {
      final q = Question.fromJson({
        'id': 'q1',
        'question': 'Q?',
        'options': ['A', 'B', 'C', 'D'],
        'correctIndex': 0,
      });
      expect(q.level, 1);
      expect(q.deepDive, isNull);
    });
  });

  group('Subcategory.questionFileForLevel', () {
    test('builds the domain-qualified path', () {
      final sub = Subcategory(
        id: 'literature_classics',
        domainId: 'literature',
        name: 'Classics',
        description: '',
      );
      expect(
        sub.questionFileForLevel(1),
        'assets/data/questions/literature/classics_l1.json',
      );
    });
  });

  group('QuizSession', () {
    late QuizSession session;

    setUp(() {
      session = QuizSession(
        subcategory: Subcategory(
          id: 'test',
          domainId: 'test',
          name: 'Test',
          description: '',
        ),
        level: 1,
        questions: List.generate(
          10,
          (i) => Question(
            id: 'q$i',
            question: 'Question $i?',
            options: const ['A', 'B', 'C', 'D'],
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

    test('correct answer adds wager to coinsEarned', () {
      final result = session.submitAnswer(0, wager: 30);
      expect(result, true);
      expect(session.correctCount, 1);
      expect(session.coinsEarned, 30);
      expect(session.xpEarned, 100);
    });

    test('wrong answer subtracts half the wager', () {
      final result = session.submitAnswer(2, wager: 20);
      expect(result, false);
      expect(session.coinsEarned, -10);
    });

    test('completes after all questions', () {
      for (int i = 0; i < 10; i++) {
        session.submitAnswer(0);
        session.goToNext();
      }
      expect(session.isComplete, true);
      expect(session.correctCount, 10);
    });
  });

  group('PlayerState', () {
    test('serializes and deserializes', () {
      final state = PlayerState(
        braincoins: 42,
        xp: 250,
        ownedItemIds: {'item_1', 'item_2'},
        soundEnabled: false,
        unlockedLevels: {'science_basics': 2},
      );
      final json = state.toJson();
      final restored = PlayerState.fromJson(json);
      expect(restored.braincoins, 42);
      expect(restored.xp, 250);
      expect(restored.ownedItemIds, contains('item_1'));
      expect(restored.soundEnabled, false);
      expect(restored.unlockedLevel('science_basics'), 2);
    });

    test('defaults are sensible', () {
      final state = PlayerState();
      expect(state.braincoins, 0);
      expect(state.xp, 0);
      expect(state.ownedItemIds, isEmpty);
      expect(state.soundEnabled, true);
      expect(state.darkMode, false);
      expect(state.unlockedLevel('anything'), 1);
    });

    test('completion returns correct value', () {
      final state = PlayerState(
        scorecard: {'science_basics_l1': 8},
      );
      expect(state.completion('science_basics', 1), 0.8);
      expect(state.completion('science_basics', 2), 0.0);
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
        'slotId': 'bookshelf_a',
        'placeholderColor': '#C0392B',
        'starter': false,
        'bookVariant': 2,
      };
      final item = LibraryItem.fromJson(json);
      expect(item.id, 'test_item');
      expect(item.category, ItemCategory.books);
      expect(item.price, 15);
      expect(item.slotId, 'bookshelf_a');
      expect(item.placeholderColor, '#C0392B');
      expect(item.starter, false);
      expect(item.bookVariant, 2);
    });

    test('defaults starter to false when absent', () {
      final json = {
        'id': 'no_starter',
        'name': 'Thing',
        'description': '',
        'category': 'decorations',
        'price': 5,
        'imageAsset': 'x.png',
        'slotId': 'clock',
      };
      final item = LibraryItem.fromJson(json);
      expect(item.starter, false);
      expect(item.placeholderColor, isNull);
      expect(item.bookVariant, isNull);
    });
  });
}
