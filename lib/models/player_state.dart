class PlayerState {
  int braincoins;
  Set<String> ownedItemIds;
  Map<String, int> genreBestScores;
  Map<String, int> genreTimesPlayed;
  bool soundEnabled;
  bool notificationsEnabled;
  bool darkMode;

  PlayerState({
    this.braincoins = 0,
    Set<String>? ownedItemIds,
    Map<String, int>? genreBestScores,
    Map<String, int>? genreTimesPlayed,
    this.soundEnabled = true,
    this.notificationsEnabled = true,
    this.darkMode = false,
  })  : ownedItemIds = ownedItemIds ?? {},
        genreBestScores = genreBestScores ?? {},
        genreTimesPlayed = genreTimesPlayed ?? {};

  double genreCompletion(String genreId) {
    return (genreBestScores[genreId] ?? 0) / 8.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'braincoins': braincoins,
      'ownedItemIds': ownedItemIds.toList(),
      'genreBestScores': genreBestScores,
      'genreTimesPlayed': genreTimesPlayed,
      'soundEnabled': soundEnabled,
      'notificationsEnabled': notificationsEnabled,
      'darkMode': darkMode,
    };
  }

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    return PlayerState(
      braincoins: json['braincoins'] as int? ?? 0,
      ownedItemIds: Set<String>.from(json['ownedItemIds'] as List? ?? []),
      genreBestScores: Map<String, int>.from(
        json['genreBestScores'] as Map? ?? {},
      ),
      genreTimesPlayed: Map<String, int>.from(
        json['genreTimesPlayed'] as Map? ?? {},
      ),
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
    );
  }
}
