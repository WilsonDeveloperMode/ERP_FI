import 'package:flutter/material.dart';

/// Francis Interior palette, taken from the logo and francisinterior.com:
/// warm camel, deep espresso, and soft warm whites.
abstract final class AppColors {
  /// Brand camel (francisinterior.com accent, #B39271).
  static const primary = Color(0xFFB39271);

  /// Darker camel for text and icons on light backgrounds.
  static const secondary = Color(0xFF8E7051);

  /// Page background: a very light warm white.
  static const canvas = Color(0xFFF8F6F3);
  static const card = Color(0xFFFFFFFF);

  /// Headings and primary buttons: deep espresso.
  static const ink = Color(0xFF2B2622);
  static const textPrimary = Color(0xFF4F4842);
  static const textSecondary = Color(0xFF857C74);

  /// Quiet fills: table headers, input backgrounds, chips.
  static const surfaceTint = Color(0xFFF3EFEA);
  static const border = Color(0xFFE9E3DC);

  /// Selected rows and highlights, a light camel wash.
  static const glaze = Color(0xFFF1E8DE);

  static const success = Color(0xFF4F8A6B);
  static const warning = Color(0xFFC48F3A);
  static const danger = Color(0xFFC0605A);
  static const shadow = Color(0x10000000);

  /// Sidebar: deep espresso so the camel logo and white text stand out.
  static const sidebar = Color(0xFF2A2420);
  static const sidebarOverlay = Color(0xFF3A322C);

  /// Top bar is white with a thin border.
  static const appBar = Color(0xFFFFFFFF);
  static const heroTop = Color(0xFFFCFBF9);
}
