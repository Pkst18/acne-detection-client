import 'package:flutter/material.dart';

class AppColors {
  // Primary Gradient
  static const Color primaryStart = Color(0xFF4ECDC4);
  static const Color primaryMid = Color(0xFF44B4E0);
  static const Color primaryEnd = Color(0xFF2E7FB8);

  // Background
  static const Color backgroundLight = Color(0xFFF0F4FF);
  static const Color backgroundWhite = Color.fromARGB(255, 255, 255, 255);

  // Card Gradients
  static const Color cardGradientStart = Color(0xFFE0F7FA);
  static const Color cardGradientMid = Color(0xFFE8F5FF);
  static const Color cardGradientEnd = Color(0xFFF0F4FF);

  // Status Colors
  static const Color successGreen = Color(0xFF2E7C31);
  static const Color warningOrange = Color.fromARGB(255, 255, 152, 0);
  static const Color errorRed = Color.fromARGB(255, 244, 67, 54);
  static const Color infoBlue = Color(0xFF2E7FB8);
}

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryStart,
      AppColors.primaryMid,
      AppColors.primaryEnd,
    ],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.cardGradientStart,
      AppColors.cardGradientMid,
      AppColors.cardGradientEnd,
    ],
  );

  static LinearGradient blueGradient = LinearGradient(
    colors: [
      Colors.blue[400]!,
      Colors.blue[600]!,
    ],
  );

  static LinearGradient tealGradient = LinearGradient(
    colors: [
      Colors.teal[400]!,
      Colors.teal[600]!,
    ],
  );

  static LinearGradient orangeGradient = LinearGradient(
    colors: [
      Colors.orange[400]!,
      Colors.orange[600]!,
    ],
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

class AppBorders {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;
}

class AppShadows {
  static const BoxShadow cardShadow = BoxShadow(
    color: Color.fromARGB(15, 0, 0, 0),
    blurRadius: 30,
    offset: Offset(0, 12),
  );

  static const BoxShadow smallShadow = BoxShadow(
    color: Color.fromARGB(10, 0, 0, 0),
    blurRadius: 8,
    offset: Offset(0, 4),
  );
}

class AppFontSizes {
  static const double xs = 12;
  static const double sm = 13;
  static const double md = 14;
  static const double lg = 15;
  static const double xl = 16;
  static const double xxl = 18;
  static const double xxxl = 44;
}

class AppFontWeights {
  static const FontWeight normal = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extrabold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}
