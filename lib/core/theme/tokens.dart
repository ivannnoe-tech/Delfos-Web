import 'package:flutter/material.dart';

class DelfosColors {
  const DelfosColors._();

  static const primary = Color(0xFF1D4ED8);
  static const primaryDark = Color(0xFF60A5FA);
  static const secondary = Color(0xFF0F766E);
  static const secondaryDark = Color(0xFF2DD4BF);
  static const success = Color(0xFF15803D);
  static const successDark = Color(0xFF4ADE80);
  static const warning = Color(0xFFB45309);
  static const warningDark = Color(0xFFFBBF24);
  static const danger = Color(0xFFB91C1C);
  static const dangerDark = Color(0xFFF87171);
  static const info = Color(0xFF0369A1);
  static const infoDark = Color(0xFF38BDF8);

  static const lightBackground = Color(0xFFF8FAFC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceMuted = Color(0xFFF1F5F9);
  static const lightBorder = Color(0xFFE2E8F0);
  static const lightText = Color(0xFF0F172A);
  static const lightMutedText = Color(0xFF64748B);

  static const darkBackground = Color(0xFF0F172A);
  static const darkSurface = Color(0xFF1E293B);
  static const darkSurfaceMuted = Color(0xFF334155);
  static const darkBorder = Color(0xFF475569);
  static const darkText = Color(0xFFF8FAFC);
  static const darkMutedText = Color(0xFFCBD5E1);
}

class DelfosSpacing {
  const DelfosSpacing._();

  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

class DelfosRadius {
  const DelfosRadius._();

  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
}

class DelfosOpacity {
  const DelfosOpacity._();

  static const hover = 0.08;
  static const pressed = 0.12;
  static const selected = 0.14;
  static const subtle = 0.62;
  static const disabled = 0.38;
}

class DelfosShadows {
  const DelfosShadows._();

  static const subtle = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];
}

class DelfosTypography {
  const DelfosTypography._();

  static const labelWeight = FontWeight.w700;
  static const titleWeight = FontWeight.w800;
  static const bodyLetterSpacing = 0.0;
}

class DelfosBreakpoints {
  const DelfosBreakpoints._();

  static const mobile = 640.0;
  static const tablet = 1024.0;
  static const desktop = 1440.0;
}

class DelfosDurations {
  const DelfosDurations._();

  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 220);
}
