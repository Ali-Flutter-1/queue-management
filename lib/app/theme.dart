import 'package:flutter/material.dart';

import '../core/l10n/generated/app_localizations.dart';

/// Visual language from the Stitch designs (docs/design/STITCH_PROMPTS.md):
/// deep teal primary, warm amber accent for "your turn"/highlights, soft
/// light surfaces, 16px cards, 12px buttons, big bold numbers.
abstract final class AppColors {
  static const teal = Color(0xFF2E6B63);
  static const tealDark = Color(0xFF1F4F49);
  static const tealSoft = Color(0xFFE7F2EF);
  static const amber = Color(0xFFF2A33A);
  static const amberSoft = Color(0xFFFFF1DC);
  static const amberInk = Color(0xFF8A5300);
  static const page = Color(0xFFF5F7FA);
  static const line = Color(0xFFE3E8EE);
  static const ink = Color(0xFF111827);
  static const inkMuted = Color(0xFF5B6472);
  static const success = Color(0xFF1F8A4C);
  static const successSoft = Color(0xFFE5F5EC);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFE8EFFE);
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: AppColors.teal, brightness: b);
    final scheme = dark
        ? base
        : base.copyWith(
            primary: AppColors.teal,
            onPrimary: Colors.white,
            primaryContainer: AppColors.tealSoft,
            onPrimaryContainer: AppColors.tealDark,
            tertiary: AppColors.amber,
            tertiaryContainer: AppColors.amberSoft,
            onTertiaryContainer: AppColors.amberInk,
            surface: Colors.white,
            onSurface: AppColors.ink,
            onSurfaceVariant: AppColors.inkMuted,
            outlineVariant: AppColors.line,
            surfaceContainerHighest: const Color(0xFFEEF2F6),
            surfaceContainerLowest: Colors.white,
          );
    final radius12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? scheme.surface : AppColors.page,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? scheme.surface : AppColors.page,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: dark ? scheme.surfaceContainer : Colors.white,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: radius12,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: radius12,
          side: BorderSide(color: dark ? scheme.outline : AppColors.line),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        backgroundColor: dark ? scheme.surfaceContainer : Colors.white,
        selectedColor: dark ? scheme.primaryContainer : AppColors.teal,
        secondarySelectedColor: AppColors.teal,
        labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        checkmarkColor: dark ? scheme.onPrimaryContainer : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? scheme.surfaceContainer : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      dividerTheme: DividerThemeData(color: dark ? scheme.outlineVariant : AppColors.line),
      // One look for every add/edit/confirm dialog and picker sheet.
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? scheme.surfaceContainerHigh : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        ),
        titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: scheme.onSurface),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? scheme.surfaceContainerHigh : Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: dark ? scheme.surfaceContainerHigh : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: dark ? scheme.outlineVariant : AppColors.line),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.tealDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? scheme.primary : null),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
        displayMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
        headlineLarge: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Small rounded label ("Open", "Recommended", "32–48 min").
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.icon, this.background, this.foreground, this.dot = false});

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;

  /// Leading status dot instead of an icon.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final fg = foreground ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 7, height: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// App mark: three dots turning into a check (from the design brief).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.showName = true});

  final bool showName;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(9)),
          child: Icon(Icons.done_all_rounded, size: 20, color: color),
        ),
        if (showName) ...[
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context).appTitle, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: color)),
        ],
      ],
    );
  }
}
