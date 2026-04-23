import 'package:flutter/foundation.dart';
import '../models/player_state.dart';
import '../services/storage_service.dart';

class PlayerProvider extends ChangeNotifier {
  final StorageService _storage;
  late PlayerState _state;

  PlayerProvider(this._storage) {
    _state = _storage.loadPlayerState();
  }

  int get braincoins => _state.braincoins;
  Set<String> get ownedItemIds => _state.ownedItemIds;
  bool get soundEnabled => _state.soundEnabled;
  bool get notificationsEnabled => _state.notificationsEnabled;
  bool get darkMode => _state.darkMode;
  Map<String, int> get genreBestScores => _state.genreBestScores;

  double genreCompletion(String genreId) => _state.genreCompletion(genreId);
  int genreBestScore(String genreId) => _state.genreBestScores[genreId] ?? 0;
  int genreTimesPlayed(String genreId) =>
      _state.genreTimesPlayed[genreId] ?? 0;

  void addBraincoins(int amount) {
    _state.braincoins += amount;
    _save();
    notifyListeners();
  }

  bool purchaseItem(String itemId, int price) {
    if (_state.braincoins < price) return false;
    _state.braincoins -= price;
    _state.ownedItemIds.add(itemId);
    _save();
    notifyListeners();
    return true;
  }

  void recordQuizResult(String genreId, int score) {
    final current = _state.genreBestScores[genreId] ?? 0;
    if (score > current) _state.genreBestScores[genreId] = score;
    _state.genreTimesPlayed[genreId] =
        (_state.genreTimesPlayed[genreId] ?? 0) + 1;
    _save();
    notifyListeners();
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
