import 'package:flutter/material.dart';

/// SkillSwap Design System — Claymorphism-lite × Flat Design hybrid.
/// Recommended by ui-ux-pro-max for educational/campus apps:
/// fun, minimalist, clean — NOT childish, NOT stiff corporate.
///
/// Base: Dinus Navy Blue header (structural familiarity for UDINUS students).
/// Cards: Crisp white with soft clay shadows (4px outer, no harsh lines).
/// Accents: Vibrant flat pops — Blue, Amber, Green, Coral, Sky.
/// Background: Warm off-white `#F0F4FF` (learning blue tint, airy feel).
class AppColors {
  AppColors._();

  // ─── Backgrounds & Surfaces ───────────────────────────────────────────────
  static const Color background = Color(0xFFF0F4FF);      // Airy learning-blue tint
  static const Color surface = Color(0xFFFFFFFF);         // Pure white card
  static const Color surfaceVariant = Color(0xFFEFF2FB);  // Soft lavender-blue fill
  static const Color surfaceHover = Color(0xFFE4EAF9);    // Pressed/hover state
  static const Color border = Color(0xFFDDE3F4);          // Very soft periwinkle border
  static const Color borderHighlight = Color(0xFF2563EB); // Focus ring
  static const Color skeletonBase = Color(0xFFDCE4F5);    // Soft periwinkle skeleton bone
  static const Color skeletonHighlight = Color(0xFFF6F9FF); // Warm ice-white shimmer sweep

  // ─── Dinus Navy Header (structural brand anchor) ──────────────────────────
  static const Color headerNavy = Color(0xFF0D1B4B);      // Deep Dinus Navy
  static const Color dinusNavyDark = headerNavy;          // Alias for header navy
  static const Color headerNavyAccent = Color(0xFF1A3270);// Lighter Navy gradient stop
  static const Color navyFill = Color(0xFFE9EEF9);        // Soft Dinus Navy tint
  static const Color primary = Color(0xFF2563EB);         // Learning Blue (Dinus + EdTech)
  static const Color primaryLight = Color(0xFF60A5FA);    // Sky Blue (accessible)
  static const Color primaryDark = Color(0xFF1E40AF);     // Deep Blue
  static const Color primaryFill = Color(0xFFEFF6FF);     // Blue 50 tint

  // ─── DINUSVERSE-inspired Feature Colors (vibrant, flat, fun) ─────────────
  static const Color dinusGreen = Color(0xFF16A34A);      // Presensi / Kehadiran Green
  static const Color dinusBlue = Color(0xFF2563EB);       // Portal / Eksplorasi Blue
  static const Color dinusAmber = Color(0xFFF59E0B);      // Token / Dompet Amber
  static const Color dinusPurple = Color(0xFF7C3AED);     // Jadwal / KRS (kept but NOT as primary)
  static const Color dinusCoral = Color(0xFFF43F5E);      // Alert / Notifikasi Coral
  static const Color dinusTeal = Color(0xFF0891B2);       // Minta Diajari Teal

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient dinusHeaderGradient = LinearGradient(
    colors: [Color(0xFF0D1B4B), Color(0xFF1A3270)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangePinkGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    colors: [Color(0x1A2563EB), Colors.transparent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFF0F4FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Semantic Status ──────────────────────────────────────────────────────
  static const Color tokenGold = Color(0xFFF59E0B);
  static const Color tokenGoldDark = Color(0xFFB45309);    // WCAG AA >= 4.5:1 on white/amber tint
  static const Color tokenGoldBg = Color(0xFFFEF3C7);      // Soft amber surface
  static const Color escrowPurple = Color(0xFF7C3AED);
  static const Color escrowPurpleDark = Color(0xFF6D28D9); // WCAG AA >= 4.5:1 on white/tint
  static const Color escrowPurpleBg = Color(0xFFF3E8FF);   // Soft purple surface
  static const Color success = Color(0xFF16A34A);
  static const Color dinusGreenDark = Color(0xFF15803D);   // WCAG AA >= 4.5:1 on green tint
  static const Color dinusGreenBg = Color(0xFFDCFCE7);     // Soft green surface
  static const Color info = Color(0xFF0891B2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFF43F5E);
  static const Color dangerDark = Color(0xFFBE123C);       // WCAG AA >= 4.5:1 on light surface

  // ─── Text (all WCAG AA on white & #F0F4FF background) ────────────────────
  static const Color textPrimary = Color(0xFF0F172A);     // Slate 900 — >14:1 on white
  static const Color textSecondary = Color(0xFF475569);   // Slate 600 — >7:1
  static const Color textTertiary = Color(0xFF64748B);    // Slate 500 — >= 4.5:1 on white
  static const Color textMuted = Color(0xFFCBD5E1);       // Slate 300

  // ─── On-Header ───────────────────────────────────────────────────────────
  static const Color textOnNavy = Color(0xFFFFFFFF);
  static const Color textOnNavySecondary = Color(0xFFBFDBFE); // Blue 200

  // ─── Claymorphism-lite Elevation Tokens ───────────────────────────────────
  static const List<BoxShadow> clayShadow = [
    BoxShadow(
      color: Color(0x120F172A),
      offset: Offset(0, 6),
      blurRadius: 16,
    ),
    BoxShadow(
      color: Color(0x060F172A),
      offset: Offset(0, 2),
      blurRadius: 4,
    ),
  ];

  static const List<BoxShadow> headerShadow = [
    BoxShadow(
      color: Color(0x1F0D1B4B),
      offset: Offset(0, 8),
      blurRadius: 16,
    ),
  ];
}
