import 'package:flutter/material.dart';

abstract final class AppGradients {
  static const LinearGradient primary = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[Color(0xFF0B1739), Color(0xFF1F409F)],
    stops: <double>[0.0, 0.4],
  );

  static const LinearGradient appBar = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: <Color>[Color(0xFF242F5A), Color(0xFF2D4192)],
    stops: <double>[0.2, 0.6],
  );
}
