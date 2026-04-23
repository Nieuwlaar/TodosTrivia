import 'package:hive_flutter/hive_flutter.dart';
import '../models/player_state.dart';

class StorageService {
  static const String _playerBoxName = 'player';
  static const String _playerKey = 'state';
  late Box _playerBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _playerBox = await Hive.openBox(_playerBoxName);
  }

  PlayerState loadPlayerState() {
    final json = _playerBox.get(_playerKey);
    if (json == null) return PlayerState();
    return PlayerState.fromJson(Map<String, dynamic>.from(json));
  }

  Future<void> savePlayerState(PlayerState state) async {
    await _playerBox.put(_playerKey, state.toJson());
  }

  Future<void> clearAll() async {
    await _playerBox.clear();
  }
}
