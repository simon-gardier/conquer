import 'package:flutter/material.dart';

class ConquerColors {
  static const Color black = Color(0xff131313);
  static const Color blackBarrier = Colors.black54;
  static const Color primaryGreen = Color.fromARGB(255, 99, 233, 81);
  static const Color secondaryGreen = Color.fromARGB(255, 47, 145, 34);
  static const Color backgroundBlue = Color.fromARGB(255, 45, 86, 121);

  static final Color territoryBorder = Colors.black.withValues(alpha: 0.5);
  static const Color continentBorder = Colors.black;

  static const Color selectedBorder = Colors.yellow;
  static final Color selectedFill = Colors.yellow.withValues(alpha: 0.3);

  static const Color secondarySelectedBorder = Colors.orangeAccent;
  static final Color secondarySelectedFill = Colors.orangeAccent.withValues(
    alpha: 0.25,
  );

  static final Color adjacentFill = Colors.blue.withValues(alpha: 0.25);

  static const Color ocean = Color.fromARGB(255, 51, 96, 192);
  static const Color land = Color(0xFF888888);

  static final Color linkNotSelected = const Color.fromARGB(
    255,
    255,
    255,
    255,
  ).withValues(alpha: 0.7);
  static const Color linkSelected = selectedBorder;

  static const Color unitsText = Colors.white;
  static const Color unitsShadow = Colors.black;

  static const Color primaryRed = Color.fromARGB(255, 233, 81, 81);
  static const Color secondaryRed = Color.fromARGB(255, 145, 34, 34);

  static const Color primaryOrange = Color.fromARGB(255, 255, 165, 0);
  static const Color secondaryOrange = Color.fromARGB(255, 180, 115, 0);

  static const Color secondaryBlue = Color.fromARGB(255, 24, 58, 87);

  static const Color cardBorder = Colors.white24;
}
