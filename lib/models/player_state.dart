class PlayerState {
  int braincoins;
  int xp;
  Set<String> ownedItemIds;

  /// Which item (id) is equipped in each slot. One item per slot; buying a
  /// new variant replaces the previous one.
  Map<String, String> equippedItems;

  /// Books equipped on each bookshelf slot, in render order (row-major).
  /// Key is the bookshelf slotId, value is the list of book itemIds.
  Map<String, List<String>> equippedBooks;

  // Per-subcategory progress: stored as best score (correct count out of 10)
  // keyed by "{subcategoryId}_l{level}".
  Map<String, int> scorecard;
  Map<String, int> timesPlayed;

  // Highest unlocked level per subcategory (default 1).
  Map<String, int> unlockedLevels;

  // Streak tracking for daily login bonuses / furniture rewards.
  int currentStreak;
  String? lastPlayedIsoDate; // YYYY-MM-DD

  bool soundEnabled;
  bool notificationsEnabled;
  bool darkMode;

  PlayerState({
    this.braincoins = 0,
    this.xp = 0,
    Set<String>? ownedItemIds,
    Map<String, String>? equippedItems,
    Map<String, List<String>>? equippedBooks,
    Map<String, int>? scorecard,
    Map<String, int>? timesPlayed,
    Map<String, int>? unlockedLevels,
    this.currentStreak = 0,
    this.lastPlayedIsoDate,
    this.soundEnabled = true,
    this.notificationsEnabled = true,
    this.darkMode = false,
  })  : ownedItemIds = ownedItemIds ?? {},
        equippedItems = equippedItems ?? {},
        equippedBooks = equippedBooks ?? {},
        scorecard = scorecard ?? {},
        timesPlayed = timesPlayed ?? {},
        unlockedLevels = unlockedLevels ?? {};

  static String scoreKey(String subcategoryId, int level) =>
      '${subcategoryId}_l$level';

  int bestScore(String subcategoryId, int level) =>
      scorecard[scoreKey(subcategoryId, level)] ?? 0;

  int unlockedLevel(String subcategoryId) => unlockedLevels[subcategoryId] ?? 1;

  /// 0.0-1.0 completion for a (subcategory, level) pair, out of 10.
  double completion(String subcategoryId, int level) =>
      bestScore(subcategoryId, level) / 10.0;

  Map<String, dynamic> toJson() => {
        'braincoins': braincoins,
        'xp': xp,
        'ownedItemIds': ownedItemIds.toList(),
        'equippedItems': equippedItems,
        'equippedBooks': equippedBooks,
        'scorecard': scorecard,
        'timesPlayed': timesPlayed,
        'unlockedLevels': unlockedLevels,
        'currentStreak': currentStreak,
        'lastPlayedIsoDate': lastPlayedIsoDate,
        'soundEnabled': soundEnabled,
        'notificationsEnabled': notificationsEnabled,
        'darkMode': darkMode,
      };

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    return PlayerState(
      braincoins: json['braincoins'] as int? ?? 0,
      xp: json['xp'] as int? ?? 0,
      ownedItemIds: Set<String>.from(json['ownedItemIds'] as List? ?? []),
      equippedItems:
          Map<String, String>.from(json['equippedItems'] as Map? ?? {}),
      equippedBooks: (json['equippedBooks'] as Map? ?? {}).map(
        (k, v) => MapEntry(k as String, List<String>.from(v as List)),
      ),
      scorecard:
          Map<String, int>.from(json['scorecard'] as Map? ?? {}),
      timesPlayed:
          Map<String, int>.from(json['timesPlayed'] as Map? ?? {}),
      unlockedLevels:
          Map<String, int>.from(json['unlockedLevels'] as Map? ?? {}),
      currentStreak: json['currentStreak'] as int? ?? 0,
      lastPlayedIsoDate: json['lastPlayedIsoDate'] as String?,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
    );
  }
}
