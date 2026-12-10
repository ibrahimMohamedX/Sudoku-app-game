import 'package:flutter/material.dart';

abstract final class AppShadows {
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(
      color: Colors.black12,
      blurRadius: 10,
      spreadRadius: 0,
      offset: Offset(0, 5),
    ),
  ];

  static const List<BoxShadow> medium = <BoxShadow>[
    BoxShadow(
      color: Colors.black26,
      blurRadius: 16,
      spreadRadius: 0,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> primary = <BoxShadow>[
    BoxShadow(
      color: Color(0x33007AFF),
      blurRadius: 10,
      spreadRadius: 0,
      offset: Offset(0, 0),
    ),
  ];

  static const List<BoxShadow> danger = <BoxShadow>[
    BoxShadow(
      color: Color(0x64FF3A6E),
      blurRadius: 10,
      spreadRadius: 0,
      offset: Offset(0, 0),
    ),
  ];

  static List<BoxShadow> colored(Color color) => <BoxShadow>[
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 10,
      spreadRadius: 0,
      offset: const Offset(0, 5),
    ),
  ];
}
