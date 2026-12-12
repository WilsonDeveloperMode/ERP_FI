import 'package:flutter/material.dart';

/// Francis Interior palette: the bronze of the logo, with the showroom's
/// charcoal cladding, ivory stone and palm green.
abstract final class AppColors {
  /// The logo's bronze.
  static const primary = Color(0xFFA98D73);

  /// Lighter bronze for text and icons on charcoal.
  static const goldLight = Color(0xFFCFB89F);

  /// Darker bronze for text and icons on light backgrounds.
  static const secondary = Color(0xFF7C614A);

  /// Page background: ivory stone.
  static const canvas = Color(0xFFF5F1E8);
  static const card = Color(0xFFFFFDF8);

  /// Headings and primary buttons: the charcoal of the facade.
  static const ink = Color(0xFF231E1D);
  static const textPrimary = Color(0xFF47403B);
  static const textSecondary = Color(0xFF7B7169);

  /// Quiet fills: table headers, input backgrounds, chips.
  static const surfaceTint = Color(0xFFEFE9DB);
  static const border = Color(0xFFE1D8C4);

  /// Selected rows and highlights, a pale bronze wash.
  static const glaze = Color(0xFFEFE5D8);

  /// Palm green, burnished amber and brick red.
  static const success = Color(0xFF536B32);
  static const warning = Color(0xFFBF7B22);
  static const danger = Color(0xFFA9443A);

  /// Section header band on offers (the printed quotation's green bar).
  static const sectionBand = Color(0xFFDDE5C8);
  static const shadow = Color(0x14231E1D);

  static const sidebar = Color(0xFF231E1D);
  static const sidebarOverlay = Color(0xFF342C2A);

  static const appBar = Color(0xFFFFFDF8);
  static const heroTop = Color(0xFFFAF7F0);
}
