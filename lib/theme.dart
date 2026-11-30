import 'package:flutter/material.dart';

/// Rice-Secure design tokens: "paddy & paper".
///
/// Warm rice-paper backgrounds, deep forest green for structure, and a
/// grain-gold accent used sparingly for priority and weather emphasis.
class AppColors {
  AppColors._();

  // Greens
  static const Color forest = Color(0xFF0E3B2B);
  static const Color leaf = Color(0xFF1F6B45);
  static const Color sage = Color(0xFFE2EBDC);
  static const Color mist = Color(0xFFF1F3EA);

  // Paper
  static const Color paper = Color(0xFFF8F4EA);
  static const Color card = Color(0xFFFFFDF8);
  static const Color line = Color(0xFFE6E0CF);

  // Text
  static const Color ink = Color(0xFF14261D);
  static const Color muted = Color(0xFF66726A);

  // Gold (grain)
  static const Color gold = Color(0xFFC48A1F);
  static const Color goldDeep = Color(0xFF8F620C);
  static const Color goldSoft = Color(0xFFF6E7BE);

  // Weather / status
  static const Color storm = Color(0xFF2C5266);
  static const Color stormDeep = Color(0xFF15293A);
  static const Color govBlue = Color(0xFF1F4E6B);
  static const Color govSoft = Color(0xFFDCE8F0);
  static const Color danger = Color(0xFFB3412E);
}

class AppFonts {
  AppFonts._();

  static const String serif = 'DMSerifDisplay';
  static const String sans = 'Lato';
}

/// Display type. DM Serif Display ships in a single weight, so we never ask
/// for bold (that would produce faux-bold).
TextStyle serif(
  double size, {
  Color color = AppColors.forest,
  double height = 1.12,
  double letterSpacing = -0.2,
}) {
  return TextStyle(
    fontFamily: AppFonts.serif,
    fontSize: size,
    fontWeight: FontWeight.w400,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Body type. Lato is bundled in 400 / 700 / 900.
TextStyle sans(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.ink,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Shared text-field look. Built per-field (rather than via ThemeData) so it
/// stays stable across Flutter versions.
InputDecoration fieldDecoration(
  String? label, {
  String? hint,
  IconData? icon,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon, size: 20),
    prefixIconColor: AppColors.muted,
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(AppColors.line),
    enabledBorder: border(AppColors.line),
    focusedBorder: border(AppColors.leaf, 1.6),
    labelStyle: sans(14, color: AppColors.muted),
    floatingLabelStyle: sans(14, weight: FontWeight.w700, color: AppColors.leaf),
    hintStyle: sans(14, color: AppColors.muted),
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.leaf).copyWith(
    primary: AppColors.leaf,
    onPrimary: Colors.white,
    primaryContainer: AppColors.sage,
    onPrimaryContainer: AppColors.forest,
    secondary: AppColors.gold,
    onSecondary: AppColors.ink,
    secondaryContainer: AppColors.goldSoft,
    onSecondaryContainer: AppColors.goldDeep,
    surface: AppColors.card,
    onSurface: AppColors.ink,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
    error: AppColors.danger,
    surfaceTint: Colors.transparent,
  );

  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppFonts.sans,
    scaffoldBackgroundColor: AppColors.paper,
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.forest,
        foregroundColor: AppColors.paper,
        disabledBackgroundColor: AppColors.line,
        disabledForegroundColor: AppColors.muted,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: buttonShape,
        elevation: 0,
        textStyle: sans(15, weight: FontWeight.w700, letterSpacing: 0.2),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.forest,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        side: const BorderSide(color: Color(0xFFD3CBB3)),
        shape: buttonShape,
        textStyle: sans(14, weight: FontWeight.w700, letterSpacing: 0.2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.leaf,
        textStyle: sans(14, weight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.forest,
      contentTextStyle: sans(14, weight: FontWeight.w700, color: AppColors.paper),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 70,
      indicatorColor: AppColors.sage,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return sans(
          12,
          weight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? AppColors.forest : AppColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? AppColors.forest : AppColors.muted,
        );
      }),
    ),
  );
}
