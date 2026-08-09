import 'package:flutter/material.dart';

/// Brand color palette for Tal3etna – Light Coral Theme.
class AppColors {
  AppColors._();

  // ─── Brand ───
  static const Color seed = Color(0xFFE06060); // Coral red
  static const Color accent = Color(0xFF2D7170); // Teal green (prices/money)

  // ─── Surfaces ───
  static const Color background = Color(0xFFFFF8F5); // Warm off-white
  static const Color surface = Color(0xFFFFFFFF); // Pure white
  static const Color surfaceDark = Color(0xFF1D1D2E); // Dark card (summary)
  static const Color cardDark = Color(0xFF1D1D2E); // Dark card
  static const Color cardElevated = Color(0xFFFFF0ED); // Light coral tint

  // ─── Text ───
  static const Color textPrimary = Color(0xFF1D1D2E);
  static const Color textSecondary = Color(0xFF8A8A9E);

  // ─── UI Elements ───
  static const Color divider = Color(0xFFF0ECEA);
  static const Color inputFill = Color(0xFFF8F5F3);

  // ─── Status ───
  static const Color error = Color(0xFFE06060);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);

  // ─── Gradients ───
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFE06060), Color(0xFFF09060)],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF2D7170), Color(0xFF4ECDC4)],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1D1D2E), Color(0xFF2C2C3E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Person avatar colors ───
  static const List<Color> avatarColors = [
    Color(0xFFE06060), // Coral
    Color(0xFF2D7170), // Teal
    Color(0xFFE8A838), // Amber
    Color(0xFF6C63FF), // Purple
    Color(0xFF4ECDC4), // Mint
    Color(0xFFFF6B9D), // Pink
    Color(0xFF45B7D1), // Sky blue
    Color(0xFFF97068), // Salmon
  ];

  static Color avatarColor(int index) =>
      avatarColors[index % avatarColors.length];
}
