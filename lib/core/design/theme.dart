import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/data/models/profile.dart';

/// Bundled typefaces (see `assets/fonts`). No runtime downloads: the app is
/// frequently used offline.
abstract final class AppFonts {
  static const String family = 'Inter';
  static const String monoFamily = 'JetBrainsMono';
}

/// V3 Hardware Instrumentation themes ("OLED Machined" Dark & "Ceramic Braun" Light),
/// dynamically calibrated to the active performance profile accent.
class AppTheme {
  static TextTheme _buildTextTheme(Color onSurface, Color onSurfaceVariant) {
    return TextTheme(
      displayLarge: TextStyle(
        color: onSurface,
        fontSize: 48,
        height: 1.0,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.6,
      ),
      displayMedium: TextStyle(
        color: onSurface,
        fontSize: 36,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
      ),
      displaySmall: TextStyle(
        color: onSurface,
        fontSize: 28,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
      ),
      headlineLarge: TextStyle(
        color: onSurface,
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        color: onSurface,
        fontSize: 20,
        height: 1.22,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      headlineSmall: TextStyle(
        color: onSurface,
        fontSize: 18,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        color: onSurface,
        fontSize: 17.5,
        height: 1.25,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.25,
      ),
      titleMedium: TextStyle(
        color: onSurface,
        fontSize: 15.5,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      titleSmall: TextStyle(
        color: onSurface,
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(
        color: onSurface,
        fontSize: 15,
        height: 1.45,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: TextStyle(
        color: onSurface,
        fontSize: 13.5,
        height: 1.4,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        color: onSurfaceVariant,
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w500,
      ),
      labelLarge: TextStyle(
        color: onSurface,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        color: onSurface,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: TextStyle(
        color: onSurfaceVariant,
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
    ).apply(fontFamily: AppFonts.family);
  }

  static ThemeData _build({
    required ColorScheme colorScheme,
    required PerfColors perfColors,
  }) {
    final cs = colorScheme;
    final scaffoldBg = perfColors.canvas;

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: [perfColors],
      textTheme: _buildTextTheme(cs.onSurface, cs.onSurfaceVariant),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 58,
        centerTitle: false,
        titleSpacing: AppConstants.spacing16,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.35,
          color: cs.onSurface,
        ),
        iconTheme: IconThemeData(color: cs.onSurface, size: 21),
      ),
      cardTheme: CardThemeData(
        color: perfColors.panel,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: perfColors.border, width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: perfColors.border, width: 1.0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6.0,
        activeTrackColor: cs.primary,
        inactiveTrackColor: perfColors.track,
        thumbColor: cs.primary,
        overlayColor: cs.primary.withValues(alpha: 0.14),
        thumbShape: HwFaderThumbShape(ringColor: scaffoldBg),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18.0),
        valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
        valueIndicatorColor: cs.inverseSurface,
        valueIndicatorTextStyle: TextStyle(
          fontFamily: AppFonts.family,
          color: cs.onInverseSurface,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return cs.brightness == Brightness.dark
              ? const Color(0xFFE4E4E7)
              : Colors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.primary;
          return perfColors.track;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return perfColors.border;
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: perfColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: perfColors.border, width: 1.0),
        ),
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: cs.onSurface,
        ),
        contentTextStyle: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 13.5,
          height: 1.5,
          color: cs.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: perfColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: perfColors.border,
        dragHandleSize: const Size(38, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cs.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: AppFonts.family,
          color: cs.onInverseSurface,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: cs.primary,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: perfColors.border,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: CupertinoPageTransitionsBuilder()},
      ),
    );
  }

  /// Light theme calibrated to [activeProfile] ("Ceramic Braun").
  static ThemeData lightFor(ProfileType? activeProfile) {
    final pc = PerfColors.light.forProfile(activeProfile);
    final accent = pc.accent;
    return _build(
      perfColors: pc,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: accent,
        onPrimary: Colors.white,
        primaryContainer: accent.withValues(alpha: 0.14),
        onPrimaryContainer: accent,
        secondary: pc.live,
        onSecondary: Colors.white,
        secondaryContainer: pc.live.withValues(alpha: 0.14),
        onSecondaryContainer: pc.live,
        tertiary: pc.clusterMid,
        onTertiary: Colors.white,
        tertiaryContainer: pc.clusterMid.withValues(alpha: 0.14),
        onTertiaryContainer: pc.clusterMid,
        error: pc.hot,
        onError: Colors.white,
        errorContainer: const Color(0xFFFEE2E2),
        onErrorContainer: const Color(0xFF7F1D1D),
        surface: pc.canvas,
        onSurface: const Color(0xFF121215),
        surfaceContainerLowest: pc.inset,
        surfaceContainerLow: pc.panel,
        surfaceContainer: pc.chip,
        surfaceContainerHigh: pc.track,
        surfaceContainerHighest: const Color(0xFFD9D9D0),
        onSurfaceVariant: const Color(0xFF65656F),
        outline: const Color(0xFF9E9EA8),
        outlineVariant: pc.border,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: const Color(0xFF121215),
        onInverseSurface: const Color(0xFFF2F2EE),
        inversePrimary: accent,
      ),
    );
  }

  /// Dark theme calibrated to [activeProfile] ("OLED Machined").
  static ThemeData darkFor(ProfileType? activeProfile) {
    final pc = PerfColors.dark.forProfile(activeProfile);
    final accent = pc.accent;
    return _build(
      perfColors: pc,
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: accent,
        onPrimary: Colors.white,
        primaryContainer: accent.withValues(alpha: 0.16),
        onPrimaryContainer: accent,
        secondary: pc.live,
        onSecondary: const Color(0xFF04210F),
        secondaryContainer: pc.live.withValues(alpha: 0.16),
        onSecondaryContainer: pc.live,
        tertiary: pc.clusterMid,
        onTertiary: Colors.white,
        tertiaryContainer: pc.clusterMid.withValues(alpha: 0.18),
        onTertiaryContainer: const Color(0xFFDDD6FE),
        error: pc.hot,
        onError: Colors.white,
        errorContainer: const Color(0xFF450A0A),
        onErrorContainer: const Color(0xFFFEE2E2),
        surface: pc.canvas,
        onSurface: const Color(0xFFF4F4F6),
        surfaceContainerLowest: pc.inset,
        surfaceContainerLow: pc.panel,
        surfaceContainer: pc.chip,
        surfaceContainerHigh: pc.track,
        surfaceContainerHighest: const Color(0xFF2B2B34),
        onSurfaceVariant: const Color(0xFF8C8C96),
        outline: const Color(0xFF3E3E4A),
        outlineVariant: pc.border,
        shadow: Colors.black,
        scrim: Colors.black,
        inverseSurface: const Color(0xFFF4F4F6),
        onInverseSurface: const Color(0xFF070709),
        inversePrimary: accent,
      ),
    );
  }

  static final ThemeData lightTheme = lightFor(ProfileType.balanced);
  static final ThemeData darkTheme = darkFor(ProfileType.balanced);
}
