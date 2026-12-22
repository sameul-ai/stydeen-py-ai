import 'package:flutter/material.dart';

class AppColors {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color userBubble;
  final Color text;
  final Color text2;
  final Color border;
  final Color accent;
  final Color accentPressed;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color danger;

  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.userBubble,
    required this.text,
    required this.text2,
    required this.border,
    required this.accent,
    required this.accentPressed,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const light = AppColors(
    bg: Color(0xFFF5F4EE),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEFEDE4),
    userBubble: Color(0xFFEAE8DF),
    text: Color(0xFF1F1E1D),
    text2: Color(0xFF73726C),
    border: Color(0xFFE0DED5),
    accent: Color(0xFFC6613F),
    accentPressed: Color(0xFFAE5233),
    accentSoft: Color(0xFFF3E3DB),
    success: Color(0xFF2F7D4F),
    warning: Color(0xFFB7791F),
    danger: Color(0xFFB3392F),
  );

  static const dark = AppColors(
    bg: Color(0xFF262624),
    surface: Color(0xFF30302E),
    surfaceAlt: Color(0xFF1F1E1D),
    userBubble: Color(0xFF3A3A37),
    text: Color(0xFFF5F4EE),
    text2: Color(0xFFA8A69E),
    border: Color(0xFF3D3D3A),
    accent: Color(0xFFD97757),
    accentPressed: Color(0xFFC5684A),
    accentSoft: Color(0xFF44302A),
    success: Color(0xFF5DB67E),
    warning: Color(0xFFD9A441),
    danger: Color(0xFFE0645A),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class AppSpacing {
  const AppSpacing._();
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double maxChatWidth = 720;
}

class AppRadii {
  const AppRadii._();
  static const double pill = 999;
  static const double button = 12;
  static const double card = 16;
  static const double sheet = 24;
  static const double composer = 24;
  static const double code = 12;
}
