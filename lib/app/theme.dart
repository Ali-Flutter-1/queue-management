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

  /// "Open" dot and text on the always-dark teal hero banners.
  static const heroOpen = Color(0xFF7CF0B0);
}

/// The app's accent tints, one set per brightness. Screens read these through
/// `context.tones`, never [AppColors] directly, so dark mode keeps contrast
/// (ADR-045).
@immutable
class AppTones extends ThemeExtension<AppTones> {
  const AppTones({
    required this.teal,
    required this.tealDark,
    required this.tealSoft,
    required this.amber,
    required this.amberSoft,
    required this.amberInk,
    required this.line,
    required this.success,
    required this.successSoft,
    required this.info,
    required this.infoSoft,
  });

  /// Brand accent (icons, highlights). Text on [tealSoft] uses [tealDark].
  final Color teal;

  /// Strong teal text: prices, numbers and labels on [tealSoft].
  final Color tealDark;
  final Color tealSoft;
  final Color amber;
  final Color amberSoft;

  /// Text and icons on [amberSoft].
  final Color amberInk;
  final Color line;

  /// Text and icons on [successSoft] or the page.
  final Color success;
  final Color successSoft;

  /// Text and icons on [infoSoft] or the page.
  final Color info;
  final Color infoSoft;

  static const light = AppTones(
    teal: AppColors.teal,
    tealDark: AppColors.tealDark,
    tealSoft: AppColors.tealSoft,
    amber: AppColors.amber,
    amberSoft: AppColors.amberSoft,
    amberInk: AppColors.amberInk,
    line: AppColors.line,
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    info: AppColors.info,
    infoSoft: AppColors.infoSoft,
  );

  // Dark: soft tints become deep tinted surfaces; inks become light so text
  // on them stays above 4.5:1.
  static const dark = AppTones(
    teal: Color(0xFF7FD0C3),
    tealDark: Color(0xFFB9E8DF),
    tealSoft: Color(0xFF1D3935),
    amber: Color(0xFFF2A33A),
    amberSoft: Color(0xFF3A2B12),
    amberInk: Color(0xFFF7C98A),
    line: Color(0xFF2C3836),
    success: Color(0xFF6BD49A),
    successSoft: Color(0xFF16382A),
    info: Color(0xFF9DBBF7),
    infoSoft: Color(0xFF1B2944),
  );

  @override
  AppTones copyWith() => this;

  @override
  AppTones lerp(AppTones? other, double t) => other == null || t < 0.5 ? this : other;
}

extension AppTonesContext on BuildContext {
  AppTones get tones => Theme.of(this).extension<AppTones>() ?? AppTones.light;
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
      extensions: [dark ? AppTones.dark : AppTones.light],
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
        // Selected chips are primary with onPrimary text in both modes (screens
        // colour selected labels with onPrimary).
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w600),
        checkmarkColor: scheme.onPrimary,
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
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
            ),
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
          decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(9)),
          child: Icon(Icons.done_all_rounded, size: 20, color: color),
        ),
        if (showName) ...[
          const SizedBox(width: 8),
          Text(
            AppLocalizations.of(context).appTitle,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: color),
          ),
        ],
      ],
    );
  }
}

/// Keeps phone-first customer screens at a readable width on tablets and
/// desktop browsers instead of stretching cards edge to edge.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    // Only as tall as the child, so it also works in bottom bars.
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Icon and label for wide action buttons. Unlike `FilledButton.icon`, the
/// label wraps onto a second line instead of overflowing when the system
/// text size is large.
class ButtonLabel extends StatelessWidget {
  const ButtonLabel({super.key, required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 8),
      Flexible(child: Text(label, textAlign: TextAlign.center)),
    ],
  );
}

