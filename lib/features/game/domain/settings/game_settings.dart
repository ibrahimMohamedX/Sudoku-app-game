class GameSettings {
  const GameSettings({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.highlightRelated = true,
    this.showTimer = true,
    this.mistakeLimit = 3,
  });

  static const List<int> mistakeLimitOptions = <int>[0, 3, 5];

  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool highlightRelated;
  final bool showTimer;
  final int mistakeLimit;

  GameSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? highlightRelated,
    bool? showTimer,
    int? mistakeLimit,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      highlightRelated: highlightRelated ?? this.highlightRelated,
      showTimer: showTimer ?? this.showTimer,
      mistakeLimit: mistakeLimit ?? this.mistakeLimit,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'sound': soundEnabled,
    'haptics': hapticsEnabled,
    'highlight': highlightRelated,
    'timer': showTimer,
    'mistakeLimit': mistakeLimit,
  };

  static GameSettings fromJson(Object? json) {
    if (json is! Map) {
      return const GameSettings();
    }
    const defaults = GameSettings();
    final limit = json['mistakeLimit'];
    return GameSettings(
      soundEnabled: _bool(json['sound'], defaults.soundEnabled),
      hapticsEnabled: _bool(json['haptics'], defaults.hapticsEnabled),
      highlightRelated: _bool(json['highlight'], defaults.highlightRelated),
      showTimer: _bool(json['timer'], defaults.showTimer),
      mistakeLimit: limit is int && mistakeLimitOptions.contains(limit)
          ? limit
          : defaults.mistakeLimit,
    );
  }

  static bool _bool(Object? value, bool fallback) {
    return value is bool ? value : fallback;
  }
}
