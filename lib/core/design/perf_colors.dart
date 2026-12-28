import 'package:material_ui/material_ui.dart';
import 'package:manager/features/system/data/models/profile.dart';

/// Semantic, theme-aware hardware instrumentation tokens for PerfMTK V3
/// ("OLED Machined" dark & "Ceramic Braun" light).
@immutable
class PerfColors extends ThemeExtension<PerfColors> {
  const PerfColors({
    required this.accent,
    required this.live,
    required this.warm,
    required this.hot,
    required this.engine,
    required this.clusterLittle,
    required this.clusterMid,
    required this.clusterPrime,
    required this.canvas,
    required this.panel,
    required this.inset,
    required this.border,
    required this.track,
    required this.chip,
    required this.specularLip,
    required this.dotMatrix,
    required this.glassFill,
    required this.glassBorder,
    required this.navIdle,
    required this.performance,
    required this.balanced,
    required this.powersave,
    required this.powersavePlus,
    required this.noProfile,
    required this.performanceEnd,
    required this.balancedEnd,
    required this.powersaveEnd,
    required this.powersavePlusEnd,
  });

  final Color accent;
  final Color live;
  final Color warm;
  final Color hot;
  final Color engine;

  final Color clusterLittle;
  final Color clusterMid;
  final Color clusterPrime;

  // V3 Machined Surfaces & Instrumentation
  final Color canvas;
  final Color panel;
  final Color inset;
  final Color border;
  final Color track;
  final Color chip;
  final Color specularLip;
  final Color dotMatrix;

  /// Floating navigation dock fill & border.
  final Color glassFill;
  final Color glassBorder;

  /// Unselected navigation icon.
  final Color navIdle;

  final Color performance;
  final Color balanced;
  final Color powersave;
  final Color powersavePlus;
  final Color noProfile;

  final Color performanceEnd;
  final Color balancedEnd;
  final Color powersaveEnd;
  final Color powersavePlusEnd;

  /// V3 "OLED Machined" (Dark Mode)
  static const PerfColors dark = PerfColors(
    accent: Color(0xFF4A9EFF),
    live: Color(0xFF22C55E),
    warm: Color(0xFFF59E0B),
    hot: Color(0xFFEF4444),
    engine: Color(0xFF22C55E),
    clusterLittle: Color(0xFF4A9EFF),
    clusterMid: Color(0xFF8B5CF6),
    clusterPrime: Color(0xFFFF5722),
    canvas: Color(0xFF070709),
    panel: Color(0xFF111114),
    inset: Color(0xFF0C0C0F),
    border: Color(0xFF24242B),
    track: Color(0xFF1F1F26),
    chip: Color(0xFF18181E),
    specularLip: Color(0x11FFFFFF),
    dotMatrix: Color(0x16FFFFFF),
    glassFill: Color(0xFF131318),
    glassBorder: Color(0xFF24242B),
    navIdle: Color(0xFF8C8C96),
    performance: Color(0xFFFF5722),
    balanced: Color(0xFF4A9EFF),
    powersave: Color(0xFF22C55E),
    powersavePlus: Color(0xFF14B8A6),
    noProfile: Color(0xFF8C8C96),
    performanceEnd: Color(0xFFD93B0E),
    balancedEnd: Color(0xFF2563EB),
    powersaveEnd: Color(0xFF15803D),
    powersavePlusEnd: Color(0xFF0F766E),
  );

  /// V3 "Ceramic Braun" (Light Mode)
  static const PerfColors light = PerfColors(
    accent: Color(0xFF2563EB),
    live: Color(0xFF16A34A),
    warm: Color(0xFFD97706),
    hot: Color(0xFFDC2626),
    engine: Color(0xFF16A34A),
    clusterLittle: Color(0xFF2563EB),
    clusterMid: Color(0xFF4F46E5),
    clusterPrime: Color(0xFFD93B0E),
    canvas: Color(0xFFF2F2EE),
    panel: Color(0xFFFFFFFF),
    inset: Color(0xFFF7F7F4),
    border: Color(0xFFDFDFD8),
    track: Color(0xFFE5E5DE),
    chip: Color(0xFFF0F0EB),
    specularLip: Color(0xE6FFFFFF),
    dotMatrix: Color(0x160F0F14),
    glassFill: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFDFDFD8),
    navIdle: Color(0xFF65656F),
    performance: Color(0xFFD93B0E),
    balanced: Color(0xFF2563EB),
    powersave: Color(0xFF15803D),
    powersavePlus: Color(0xFF0F766E),
    noProfile: Color(0xFF65656F),
    performanceEnd: Color(0xFFB92E07),
    balancedEnd: Color(0xFF1D4ED8),
    powersaveEnd: Color(0xFF166534),
    powersavePlusEnd: Color(0xFF115E59),
  );

  /// Calibrates the primary cockpit accent to the active performance profile.
  PerfColors forProfile(ProfileType? activeProfile) => copyWith(
        accent: profile(activeProfile ?? ProfileType.balanced),
      );

  /// Accent color of a performance profile (`null` = no profile selected).
  Color profile(ProfileType? type) => switch (type) {
        ProfileType.performance => performance,
        ProfileType.balanced => balanced,
        ProfileType.powersave => powersave,
        ProfileType.powersavePlus => powersavePlus,
        null => noProfile,
      };

  List<Color> profileGradient(ProfileType? type, {required bool isDark}) {
    final base = profile(type);
    if (!isDark) return [base, base.withValues(alpha: 0.85)];
    return switch (type) {
      ProfileType.performance => [base, performanceEnd],
      ProfileType.balanced => [base, balancedEnd],
      ProfileType.powersave => [base, powersaveEnd],
      ProfileType.powersavePlus => [base, powersavePlusEnd],
      null => [base, base.withValues(alpha: 0.7)],
    };
  }

  /// CPU cluster color by index (little -> mid -> prime).
  Color cluster(int index) => switch (index) {
        0 => clusterLittle,
        1 => clusterMid,
        _ => clusterPrime,
      };

  /// CPU cluster accent when a SoC exposes [total] clusters (2 or 3 usually).
  Color clusterAccent(int index, int total) {
    if (total == 3) return cluster(index);
    if (total == 2) return index == 0 ? clusterLittle : clusterPrime;
    return accent;
  }

  /// Temperature severity color (°C).
  Color tempColor(double celsius) {
    if (celsius >= 70.0) return hot;
    if (celsius >= 55.0) return warm;
    return live;
  }

  /// Severity color for segment [index] of a thermal meter.
  Color thermalSegment(int index) {
    if (index >= 5) return hot;
    if (index >= 3) return warm;
    return live;
  }

  @override
  PerfColors copyWith({
    Color? accent,
    Color? live,
    Color? warm,
    Color? hot,
    Color? engine,
    Color? clusterLittle,
    Color? clusterMid,
    Color? clusterPrime,
    Color? canvas,
    Color? panel,
    Color? inset,
    Color? border,
    Color? track,
    Color? chip,
    Color? specularLip,
    Color? dotMatrix,
    Color? glassFill,
    Color? glassBorder,
    Color? navIdle,
    Color? performance,
    Color? balanced,
    Color? powersave,
    Color? powersavePlus,
    Color? noProfile,
    Color? performanceEnd,
    Color? balancedEnd,
    Color? powersaveEnd,
    Color? powersavePlusEnd,
  }) {
    return PerfColors(
      accent: accent ?? this.accent,
      live: live ?? this.live,
      warm: warm ?? this.warm,
      hot: hot ?? this.hot,
      engine: engine ?? this.engine,
      clusterLittle: clusterLittle ?? this.clusterLittle,
      clusterMid: clusterMid ?? this.clusterMid,
      clusterPrime: clusterPrime ?? this.clusterPrime,
      canvas: canvas ?? this.canvas,
      panel: panel ?? this.panel,
      inset: inset ?? this.inset,
      border: border ?? this.border,
      track: track ?? this.track,
      chip: chip ?? this.chip,
      specularLip: specularLip ?? this.specularLip,
      dotMatrix: dotMatrix ?? this.dotMatrix,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      navIdle: navIdle ?? this.navIdle,
      performance: performance ?? this.performance,
      balanced: balanced ?? this.balanced,
      powersave: powersave ?? this.powersave,
      powersavePlus: powersavePlus ?? this.powersavePlus,
      noProfile: noProfile ?? this.noProfile,
      performanceEnd: performanceEnd ?? this.performanceEnd,
      balancedEnd: balancedEnd ?? this.balancedEnd,
      powersaveEnd: powersaveEnd ?? this.powersaveEnd,
      powersavePlusEnd: powersavePlusEnd ?? this.powersavePlusEnd,
    );
  }

  @override
  PerfColors lerp(ThemeExtension<PerfColors>? other, double t) {
    if (other is! PerfColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PerfColors(
      accent: l(accent, other.accent),
      live: l(live, other.live),
      warm: l(warm, other.warm),
      hot: l(hot, other.hot),
      engine: l(engine, other.engine),
      clusterLittle: l(clusterLittle, other.clusterLittle),
      clusterMid: l(clusterMid, other.clusterMid),
      clusterPrime: l(clusterPrime, other.clusterPrime),
      canvas: l(canvas, other.canvas),
      panel: l(panel, other.panel),
      inset: l(inset, other.inset),
      border: l(border, other.border),
      track: l(track, other.track),
      chip: l(chip, other.chip),
      specularLip: l(specularLip, other.specularLip),
      dotMatrix: l(dotMatrix, other.dotMatrix),
      glassFill: l(glassFill, other.glassFill),
      glassBorder: l(glassBorder, other.glassBorder),
      navIdle: l(navIdle, other.navIdle),
      performance: l(performance, other.performance),
      balanced: l(balanced, other.balanced),
      powersave: l(powersave, other.powersave),
      powersavePlus: l(powersavePlus, other.powersavePlus),
      noProfile: l(noProfile, other.noProfile),
      performanceEnd: l(performanceEnd, other.performanceEnd),
      balancedEnd: l(balancedEnd, other.balancedEnd),
      powersaveEnd: l(powersaveEnd, other.powersaveEnd),
      powersavePlusEnd: l(powersavePlusEnd, other.powersavePlusEnd),
    );
  }
}

extension PerfColorsContext on BuildContext {
  PerfColors get perfColors {
    final theme = Theme.of(this);
    return theme.extension<PerfColors>() ??
        (theme.brightness == Brightness.dark
            ? PerfColors.dark
            : PerfColors.light);
  }

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
