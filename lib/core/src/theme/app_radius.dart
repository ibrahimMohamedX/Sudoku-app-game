import 'package:flutter/material.dart';

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 15;
  static const double lg = 30;
  static const double pill = 100;

  static const double input = 12;
  static const double button = 14;
  static const double card = 16;
  static const double dialog = 24;
  static const double sheet = 28;

  static final BorderRadius small = BorderRadius.circular(sm);

  static final BorderRadius medium = BorderRadius.circular(md);

  static final BorderRadius large = BorderRadius.circular(lg);

  static final BorderRadius pillRadius = BorderRadius.circular(pill);

  static BorderRadius circular(double value) => BorderRadius.circular(value);
}
