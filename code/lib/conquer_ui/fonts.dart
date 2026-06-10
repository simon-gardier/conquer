import 'package:flutter/material.dart';

class ConquerFonts {
  static TextStyle get button => const TextStyle(
    fontFamily: 'Orbitron',
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.bold,
    fontStyle: FontStyle.italic,
    letterSpacing: 1.5,
  );

  static TextStyle get screenTitle => button.copyWith(fontSize: 24);
  static TextStyle get sectionTitle => button.copyWith(fontSize: 18);
  static TextStyle get fieldLabel => button.copyWith(fontSize: 16);

  static TextStyle get buttonSmall => button.copyWith(fontSize: 14);
  static TextStyle get buttonLarge => button.copyWith(fontSize: 20);
  static TextStyle get labelSmall => fieldLabel.copyWith(fontSize: 12);
  static TextStyle get labelTiny => fieldLabel.copyWith(fontSize: 11);
  static TextStyle get titleSmall => screenTitle.copyWith(fontSize: 14);
}
