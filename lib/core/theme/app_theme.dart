import 'package:flutter/material.dart';

/// Shared spacing and notice-specific semantic colours, for both modes.
@immutable
class NoticeTokens extends ThemeExtension<NoticeTokens> {
  const NoticeTokens({
    required this.unreadSurface,
    required this.readSurface,
    required this.skeleton,
  });

  final Color unreadSurface;
  final Color readSurface;
  final Color skeleton;
  double get xs => 4;
  double get sm => 8;
  double get md => 12;
  double get lg => 16;
  double get xl => 24;
  double get xxl => 32;
  double get radius => 16;
  double get iconBox => 44;
  double get maxWidth => 680;

  static NoticeTokens of(BuildContext context) =>
      Theme.of(context).extension<NoticeTokens>()!;

  @override
  NoticeTokens copyWith({Color? unreadSurface, Color? readSurface, Color? skeleton}) =>
      NoticeTokens(
        unreadSurface: unreadSurface ?? this.unreadSurface,
        readSurface: readSurface ?? this.readSurface,
        skeleton: skeleton ?? this.skeleton,
      );

  @override
  NoticeTokens lerp(covariant NoticeTokens? other, double t) {
    if (other == null) return this;
    return NoticeTokens(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
    );
  }
}

abstract final class AppTheme {
  static const accent = Color(0xFF0891B2);
  static const pale = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
    final scheme = base.copyWith(
      primary: dark ? const Color(0xFF79D6E9) : const Color(0xFF066B83),
      onPrimary: dark ? ink : Colors.white,
      primaryContainer: dark ? const Color(0xFF183E49) : pale,
      onPrimaryContainer: dark ? const Color(0xFFB8ECF4) : ink,
      surface: dark ? const Color(0xFF101E25) : const Color(0xFFF9FBFC),
      onSurface: dark ? const Color(0xFFE9F3F5) : ink,
      onSurfaceVariant: dark ? const Color(0xFFB3C6CE) : const Color(0xFF526973),
      outlineVariant: dark ? const Color(0xFF354A54) : const Color(0xFFD8E3E8),
      error: dark ? const Color(0xFFFFB4B6) : const Color(0xFFB4232B),
      errorContainer: dark ? const Color(0xFF54282B) : const Color(0xFFFCE8E8),
      onErrorContainer: dark ? const Color(0xFFFFDADA) : const Color(0xFF852029),
    );
    final tokens = NoticeTokens(
      unreadSurface: dark ? const Color(0xFF1A3039) : Colors.white,
      readSurface: dark ? const Color(0xFF14252D) : const Color(0xFFF4F7F8),
      skeleton: dark ? const Color(0xFF30434E) : const Color(0xFFDDE6EB),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [tokens],
      dividerColor: scheme.outlineVariant,
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primaryContainer,
        backgroundColor: scheme.surface,
        checkmarkColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFFE9F3F5) : ink,
        contentTextStyle: TextStyle(color: dark ? ink : Colors.white),
        actionTextColor: dark ? const Color(0xFF066B83) : const Color(0xFF91E3F0),
      ),
    );
  }
}
