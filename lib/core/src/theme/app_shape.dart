import 'package:flutter/material.dart';

import 'app_radius.dart';

@immutable
class AppShape extends ThemeExtension<AppShape> {
  const AppShape({
    required this.small,
    required this.input,
    required this.button,
    required this.card,
    required this.dialog,
    required this.sheet,
    required this.pill,
  });

  const AppShape.rounded()
    : small = AppRadius.sm,
      input = AppRadius.input,
      button = AppRadius.button,
      card = AppRadius.card,
      dialog = AppRadius.dialog,
      sheet = AppRadius.sheet,
      pill = AppRadius.pill;

  const AppShape.soft()
    : small = 10,
      input = 16,
      button = 18,
      card = 22,
      dialog = 28,
      sheet = 32,
      pill = AppRadius.pill;

  const AppShape.sharp()
    : small = 2,
      input = 4,
      button = 4,
      card = 6,
      dialog = 8,
      sheet = 10,
      pill = AppRadius.pill;

  final double small;
  final double input;
  final double button;
  final double card;
  final double dialog;
  final double sheet;
  final double pill;

  BorderRadius get smallRadius => BorderRadius.circular(small);
  BorderRadius get checkRadius => BorderRadius.circular(small * 0.75);
  BorderRadius get inputRadius => BorderRadius.circular(input);
  BorderRadius get buttonRadius => BorderRadius.circular(button);
  BorderRadius get cardRadius => BorderRadius.circular(card);
  BorderRadius get dialogRadius => BorderRadius.circular(dialog);
  BorderRadius get pillRadius => BorderRadius.circular(pill);
  BorderRadius get sheetRadius =>
      BorderRadius.vertical(top: Radius.circular(sheet));

  static AppShape of(BuildContext context) {
    return Theme.of(context).extension<AppShape>() ?? const AppShape.rounded();
  }

  @override
  AppShape copyWith({
    double? small,
    double? input,
    double? button,
    double? card,
    double? dialog,
    double? sheet,
    double? pill,
  }) {
    return AppShape(
      small: small ?? this.small,
      input: input ?? this.input,
      button: button ?? this.button,
      card: card ?? this.card,
      dialog: dialog ?? this.dialog,
      sheet: sheet ?? this.sheet,
      pill: pill ?? this.pill,
    );
  }

  @override
  AppShape lerp(ThemeExtension<AppShape>? other, double t) {
    if (other is! AppShape) {
      return this;
    }
    double mix(double a, double b) => a + (b - a) * t;
    return AppShape(
      small: mix(small, other.small),
      input: mix(input, other.input),
      button: mix(button, other.button),
      card: mix(card, other.card),
      dialog: mix(dialog, other.dialog),
      sheet: mix(sheet, other.sheet),
      pill: mix(pill, other.pill),
    );
  }
}

extension AppShapeContext on BuildContext {
  AppShape get shape => AppShape.of(this);
}
