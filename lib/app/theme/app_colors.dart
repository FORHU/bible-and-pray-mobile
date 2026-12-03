import 'package:flutter/widgets.dart';

/// Colour tokens from the BibleNPrayer V3 prototype. One light look, on purpose.
abstract final class AppColors {
  static const bg = Color(0xFFF5F3F0);
  static const card = Color(0xFFFFFFFF);
  static const soft = Color(0xFFEFEBE7);
  static const ink = Color(0xFF2B2421);
  static const espresso = Color(0xFF3D312C);
  static const muted = Color(0xFF8C827C);
  static const line = Color(0xFFE6E1DC);
  static const star = Color(0xFFF2B33D);
  static const good = Color(0xFF4E8A5C);
  static const warm = Color(0xFFC9875E);

  /// Warm tint behind "Still praying", a full request and the report counter.
  static const warmSoft = Color(0xFFF4ECE4);

  /// Text on [warmSoft].
  static const warmText = Color(0xFF8A5A3E);

  /// Body text of the "This request is full" note.
  static const noteText = Color(0xFF6D5446);

  /// "Report this recording".
  static const flag = Color(0xFFA0503C);

  /// Inactive tab labels and input placeholders.
  static const faint = Color(0xFFA79E98);
  static const waveIdle = Color(0xFFCFC7C1);
  static const grab = Color(0xFFD5CEC8);
  static const switchOff = Color(0xFFDDD6D0);

  /// Behind photos while they draw, and behind the welcome scene.
  static const welcomeSky = Color(0xFF9DB0B4);

  /// Translucent dark glass for pills that sit on photos.
  static const glass = Color(0x8C1E1816);

  /// The dimmed layer behind bottom sheets.
  static const scrim = Color(0x661E1816);
}
