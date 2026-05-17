import 'package:flutter/material.dart';

class DelfosColors {
  const DelfosColors._();

  static const primary = Color(0xFF1D4ED8);
  static const primaryDark = Color(0xFF60A5FA);

  // Primary shade scale (from the canonical visual reference,
  // docs/visual-reference/). Phase A — defined for later phases to consume.
  static const primary50 = Color(0xFFEFF6FF);
  static const primary100 = Color(0xFFDBEAFE);
  static const primary600 = Color(0xFF2563EB);
  static const primary700 = Color(0xFF1E40AF);
  static const primary50Dark = Color(0xFF1E293B);
  static const primary100Dark = Color(0xFF1E40AF);
  static const primary600Dark = Color(0xFF93C5FD);
  static const primary700Dark = Color(0xFF1D4ED8);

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
  static const purple = Color(0xFF7C3AED);
  static const purpleDark = Color(0xFFA78BFA);

  // Tonal surfaces for badges and tinted icon chips, from the canonical
  // visual reference (`docs/visual-reference/`: `--*-bg`). Each tone resolves
  // light/dark via [Brightness]. Phase C — consumed by DelfosBadge and the
  // catalog stat card.
  static const successSurface = Color(0xFFDCFCE7);
  static const successSurfaceDark = Color(0xFF14532D);
  static const warningSurface = Color(0xFFFEF3C7);
  static const warningSurfaceDark = Color(0xFF78350F);
  static const dangerSurface = Color(0xFFFEE2E2);
  static const dangerSurfaceDark = Color(0xFF7F1D1D);
  static const infoSurface = Color(0xFFE0F2FE);
  static const infoSurfaceDark = Color(0xFF0C4A6E);
  static const purpleSurface = Color(0xFFEDE9FE);
  static const purpleSurfaceDark = Color(0xFF4C1D95);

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

  /// Modal/overlay scrim behind drawers and dialogs.
  static const scrim = Color(0x73000000);
}

/// Theme-aware semantic surfaces for shell components (sidebar / topbar).
///
/// These tints come straight from the canonical visual reference
/// (`docs/visual-reference/delfos-app.html`: `--primary-50`, `--surface-muted`)
/// and are resolved per [Brightness] because they are not part of
/// [ColorScheme]. Phase B — consumed by `DelfosSidebar`.
class DelfosShellColors {
  const DelfosShellColors._();

  /// Background of the active navigation item (`.nav-item.active`).
  static Color navSelectedSurface(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.primary50Dark
          : DelfosColors.primary50;

  /// Muted surface (`--surface-muted`) — search box, tenant pill, hovered
  /// icon buttons and the user card in the shell chrome.
  static Color mutedSurface(Brightness brightness) =>
      brightness == Brightness.dark
          ? DelfosColors.darkSurfaceMuted
          : DelfosColors.lightSurfaceMuted;

  /// Hover / focus background for navigation items (`.nav-item:hover`).
  static Color navHoverSurface(Brightness brightness) =>
      mutedSurface(brightness);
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

  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
}

class DelfosOpacity {
  const DelfosOpacity._();

  static const hover = 0.08;
  static const pressed = 0.12;
  static const selected = 0.14;
  static const subtle = 0.62;
  static const disabled = 0.38;
  static const shimmer = 0.06;
  static const skeleton = 0.10;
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

  // Elevation scale aligned with the canonical visual reference
  // (--shadow-sm / --shadow-md in docs/visual-reference/).
  static const hairline = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const card = [
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x080F172A),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const elevated = [
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static const overlay = [
    BoxShadow(
      color: Color(0x1A0F172A),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 4,
      offset: Offset(0, 2),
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

  static const micro = Duration(milliseconds: 100);
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 350);
  static const shimmer = Duration(milliseconds: 1500);
}

class DelfosCurves {
  const DelfosCurves._();

  static const defaultCurve = Curves.easeOutCubic;
  static const enterCurve = Curves.easeOut;
  static const exitCurve = Curves.easeIn;
  static const emphasizedCurve = Curves.easeInOutCubic;
}

class DelfosIconSizes {
  const DelfosIconSizes._();

  static const xs = 14.0;
  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 24.0;
  static const xl = 32.0;
}
