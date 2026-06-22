import 'package:flutter/foundation.dart';
import '../config/constants.dart';
import '../models/library_item.dart';
import '../models/player_state.dart';
import '../services/storage_service.dart';

class PlayerProvider extends ChangeNotifier {
  final StorageService _storage;
  late PlayerState _state;

  PlayerProvider(this._storage) {
    _state = _storage.loadPlayerState();
  }

  int get braincoins => _state.braincoins;
  int get xp => _state.xp;
  Set<String> get ownedItemIds => _state.ownedItemIds;
  Map<String, String> get equippedItems => _state.equippedItems;
  Map<String, List<String>> get equippedBooks => _state.equippedBooks;
  bool get soundEnabled => _state.soundEnabled;
  bool get notificationsEnabled => _state.notificationsEnabled;
  bool get darkMode => _state.darkMode;
  int get currentStreak => _state.currentStreak;

  String? equippedInSlot(String slotId) => _state.equippedItems[slotId];
  List<String> booksIn(String bookshelfSlotId) =>
      _state.equippedBooks[bookshelfSlotId] ?? const [];

  int bestScore(String subcategoryId, int level) =>
      _state.bestScore(subcategoryId, level);

  int unlockedLevel(String subcategoryId) =>
      _state.unlockedLevel(subcategoryId);

  double completion(String subcategoryId, int level) =>
      _state.completion(subcategoryId, level);

  /// Average completion across all tracked subcategories in a domain.
  /// Caller supplies the ids so we don't need a domain->subs map here.
  double domainProgress(List<String> subcategoryIds) {
    if (subcategoryIds.isEmpty) return 0;
    double total = 0;
    int count = 0;
    for (final sid in subcategoryIds) {
      for (int lvl = 1; lvl <= AppConstants.maxLevel; lvl++) {
        total += _state.completion(sid, lvl);
        count++;
      }
    }
    return count == 0 ? 0 : total / count;
  }

  /// XP level derived from total XP. Every 1000 XP = 1 level.
  int get xpLevel => (xp ~/ 1000) + 1;
  int get xpInCurrentLevel => xp % 1000;
  int get xpForNextLevel => 1000;

  void addBraincoins(int amount) {
    _state.braincoins += amount;
    if (_state.braincoins < 0) _state.braincoins = 0;
    _save();
    notifyListeners();
  }

  void addXp(int amount) {
    _state.xp += amount;
    _save();
    notifyListeners();
  }

  /// Purchases an item and auto-equips it. Books append to their target
  /// bookshelf (capped by [bookshelfCapacity]); other items replace whatever
  /// was in their slot. Returns false if the player cannot afford it, if the
  /// item is already owned and not a book, or if the target bookshelf is full.
  bool purchaseItem(LibraryItem item, {int? bookshelfCapacity}) {
    final isBook = item.category == ItemCategory.books;

    if (!isBook && _state.ownedItemIds.contains(item.id)) return false;
    if (_state.braincoins < item.price) return false;

    if (isBook) {
      final books = _state.equippedBooks[item.slotId] ?? <String>[];
      if (bookshelfCapacity != null && books.length >= bookshelfCapacity) {
        return false;
      }
      _state.equippedBooks[item.slotId] = [...books, item.id];
    } else {
      _state.equippedItems[item.slotId] = item.id;
    }

    _state.braincoins -= item.price;
    _state.ownedItemIds.add(item.id);
    _save();
    notifyListeners();
    return true;
  }

  /// Equip an already-owned non-book item in its slot, replacing any previous
  /// variant there.
  void equip(String itemId, String slotId) {
    _state.equippedItems[slotId] = itemId;
    _save();
    notifyListeners();
  }

  /// Seeds starter items into any slot that has nothing equipped. Also clears
  /// stale ownedItemIds if the player has no equipped items yet (migration
  /// from the pre-slot schema).
  void seedStartersIfNeeded(List<LibraryItem> starters) {
    var changed = false;

    if (_state.equippedItems.isEmpty && _state.ownedItemIds.isNotEmpty) {
      _state.ownedItemIds.clear();
      changed = true;
    }

    for (final s in starters) {
      if (!_state.equippedItems.containsKey(s.slotId)) {
        _state.equippedItems[s.slotId] = s.id;
        changed = true;
      }
      if (_state.ownedItemIds.add(s.id)) changed = true;
    }

    if (changed) {
      _save();
      notifyListeners();
    }
  }

  /// Records a completed quiz. Updates best score, play count, coins, xp,
  /// and unlocks the next level if the score hits the threshold.
  void recordQuizResult({
    required String subcategoryId,
    required int level,
    required int correctCount,
    required int coinsDelta,
    required int xpDelta,
  }) {
    final key = PlayerState.scoreKey(subcategoryId, level);
    final prevBest = _state.scorecard[key] ?? 0;
    if (correctCount > prevBest) _state.scorecard[key] = correctCount;
    _state.timesPlayed[key] = (_state.timesPlayed[key] ?? 0) + 1;

    _state.braincoins += coinsDelta;
    if (_state.braincoins < 0) _state.braincoins = 0;
    _state.xp += xpDelta;

    final currentUnlocked = _state.unlockedLevels[subcategoryId] ?? 1;
    if (correctCount >= AppConstants.levelUnlockThreshold &&
        level == currentUnlocked &&
        level < AppConstants.maxLevel) {
      _state.unlockedLevels[subcategoryId] = level + 1;
    }

    _bumpStreakIfNewDay();
    _save();
    notifyListeners();
  }

  void _bumpStreakIfNewDay() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final last = _state.lastPlayedIsoDate;
    if (last == today) return;
    if (last != null) {
      final lastDate = DateTime.parse(last);
      final todayDate = DateTime.parse(today);
      final diff = todayDate.difference(lastDate).inDays;
      if (diff == 1) {
        _state.currentStreak += 1;
      } else if (diff > 1) {
        _state.currentStreak = 1;
      }
    } else {
      _state.currentStreak = 1;
    }
    _state.lastPlayedIsoDate = today;
  }

  void toggleSound() {
    _state.soundEnabled = !_state.soundEnabled;
    _save();
    notifyListeners();
  }

  void toggleNotifications() {
    _state.notificationsEnabled = !_state.notificationsEnabled;
    _save();
    notifyListeners();
  }

  void toggleDarkMode() {
    _state.darkMode = !_state.darkMode;
    _save();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _state = PlayerState();
    await _storage.clearAll();
    _save();
    notifyListeners();
  }

  void _save() => _storage.savePlayerState(_state);
}
