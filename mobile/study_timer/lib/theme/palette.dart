import 'package:flutter/material.dart';

/// Palette Study Timer (fond sombre, accent turquoise et corail).
class Pal {
  static const bg = Color(0xFF080F1E);
  static const card = Color(0xFF111D30);
  static const navy = Color(0xFF14233D);
  static const mint = Color(0xFF35E0C1);
  static const coral = Color(0xFFFF806D);
  static const white = Color(0xFFF7FAFC);
  static const muted = Color(0xFF8795AA);
  static const border = Color(0xFF1E2D47);

  /// Decoration standard d'une carte.
  static BoxDecoration cardBox({double radius = 22}) => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      );
}
