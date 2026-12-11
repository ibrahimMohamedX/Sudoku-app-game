class GameSettings {
  const GameSettings({
    this.soundEnabled = true,
    this.sfxVolume = 0.8,
    this.musicEnabled = true,
    this.musicVolume = 0.5,
    this.hapticsEnabled = true,
    this.highlightRelated = true,
    this.showTimer = true,
    this.mistakeLimit = 3,
  });

  static const List<int> mistakeLimitOptions = <int>[0, 3, 5];

  final bool soundEnabled;
  final double sfxVolume;
  final bool musicEnabled;
  final double musicVolume;
  final bool hapticsEnabled;
  final bool highlightRelated;
  final bool showTimer;
  final int mistakeLimit;

  GameSettings copyWith({
    bool? soundEnabled,
    double? sfxVolume,
    bool? musicEnabled,
    double? musicVolume,
    bool? hapticsEnabled,
    bool? highlightRelated,
    bool? showTimer,
    int? mistakeLimit,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      sfxVolume: _clamp(sfxVolume ?? this.sfxVolume),
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicVolume: _clamp(musicVolume ?? this.musicVolume),
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      highlightRelated: highlightRelated ?? this.highlightRelated,
      showTimer: showTimer ?? this.showTimer,
      mistakeLimit: mistakeLimit ?? this.mistakeLimit,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'sound': soundEnabled,
    'sfxVolume': sfxVolume,
    'music': musicEnabled,
    'musicVolume': musicVolume,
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
      sfxVolume: _volume(json['sfxVolume'], defaults.sfxVolume),
      musicEnabled: _bool(json['music'], defaults.musicEnabled),
      musicVolume: _volume(json['musicVolume'], defaults.musicVolume),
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

  static double _volume(Object? value, double fallback) {
    return value is num ? _clamp(value.toDouble()) : fallback;
  }

  static double _clamp(double value) {
    if (value.isNaN) {
      return 0;
    }
    return value < 0 ? 0 : (value > 1 ? 1 : value);
  }
}
