import 'package:sudoku/core/core.dart';

/// What the player wants waiting for them on the home screen: the journey, the
/// free-play difficulty cards, or both. Asked once on the first launch, after
/// the teaching question, and changeable later in Settings.
///
/// The home screen asks this enum what to offer instead of checking the plan
/// by name, so a new or renamed plan only has to be described here.
enum PlayPlan {
  /// The journey only: no free-play difficulty cards on the home screen.
  journey,

  /// Free play first: the journey stays visible but asks before it opens.
  free,

  /// Everything: the difficulty cards and an open journey.
  both;

  String get labelKey => switch (this) {
    PlayPlan.journey => 'sudoku.plan.journey',
    PlayPlan.free => 'sudoku.plan.free',
    PlayPlan.both => 'sudoku.plan.both',
  };

  String get bodyKey => switch (this) {
    PlayPlan.journey => 'sudoku.plan.journey.body',
    PlayPlan.free => 'sudoku.plan.free.body',
    PlayPlan.both => 'sudoku.plan.both.body',
  };

  /// Whether the home screen shows the free-play difficulty cards.
  bool get offersFreePlay => switch (this) {
    PlayPlan.journey => false,
    PlayPlan.free => true,
    PlayPlan.both => true,
  };

  /// Whether the home screen offers the journey at all.
  bool get offersJourney => switch (this) {
    PlayPlan.journey => true,
    PlayPlan.free => true,
    PlayPlan.both => true,
  };

  /// Whether the journey is shown but asks before it opens.
  bool get journeyNeedsUnlock => switch (this) {
    PlayPlan.journey => false,
    PlayPlan.free => true,
    PlayPlan.both => false,
  };
}

class PlayPlanStore {
  PlayPlanStore([KeyValueStore? store])
    : _store = store ?? DevCore.locator<KeyValueStore>();

  final KeyValueStore _store;

  static final String key = StorageKeys.scoped('sudoku', 'play_plan');

  PlayPlan? get chosen {
    final raw = _store.readString(key);
    for (final plan in PlayPlan.values) {
      if (plan.name == raw) {
        return plan;
      }
    }
    return null;
  }

  bool get hasChosen => chosen != null;

  PlayPlan get plan => chosen ?? PlayPlan.both;

  Future<void> save(PlayPlan plan) => _store.write(key, plan.name);
}
