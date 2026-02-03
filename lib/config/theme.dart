import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primarySwatch: Colors.red,
      scaffoldBackgroundColor: const Color(0xFFF8F8F8),
      fontFamily: 'Poppins',
      useMaterial3: true,
    );
  }

  // Color Constants
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color lightGray = Color(0xFF6B6B6B);
  static const Color borderGray = Color(0xFFE0E0E0);
  static const Color backgroundColor = Color(0xFFF8F8F8);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color purpleAccent = Color(0xFF9C27B0);
  static const Color purpleLight = Color(0xFFE8D5F2);

  // Text Styles
  static const TextStyle headingLarge = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: darkText,
    height: 1.3,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: darkText,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: darkText,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: darkText,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: darkText,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: lightGray,
  );
}
