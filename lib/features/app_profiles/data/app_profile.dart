import 'package:installed_apps/app_info.dart';
import 'package:manager/features/system/data/models/profile.dart';

class AppDirectives {
  final int? gbe; // 0 = off, 1 = on
  final int? dramMin; // e.g. 5500000000
  final bool? chargeBypass; // true = on, false = off
  final int? uclampMax; // 0..100
  final int? gentleCharge; // e.g. 500
  final int? renderBoost; // 0 = off, 1 = on
  final int? fps; // e.g. 60, 90, 120
  final bool? disableThermal; // true = thermal off, false = thermal on
  final bool? touchGameMode; // true = game mode (480Hz + pin), false = default
  final bool? trimBg; // true = run am kill-all on launch (opt-in)
  final int? gpuMin;
  final int? gpuMax;
  final int? gedKpi; // -1 = auto, 0 = off, 1 = on (preserved round-trip, no sheet UI)
  final int? downscalePct; // 30..90 step 5 (null = 100% native)
  final List<String> extraDirectives;

  const AppDirectives({
    this.gbe,
    this.dramMin,
    this.chargeBypass,
    this.uclampMax,
    this.gentleCharge,
    this.renderBoost,
    this.fps,
    this.disableThermal,
    this.touchGameMode,
    this.trimBg,
    this.gpuMin,
    this.gpuMax,
    this.gedKpi,
    this.downscalePct,
    this.extraDirectives = const [],
  });

  bool get isEmpty =>
      gbe == null &&
      dramMin == null &&
      chargeBypass == null &&
      uclampMax == null &&
      gentleCharge == null &&
      renderBoost == null &&
      fps == null &&
      disableThermal == null &&
      touchGameMode == null &&
      trimBg == null &&
      gpuMin == null &&
      gpuMax == null &&
      gedKpi == null &&
      downscalePct == null &&
      extraDirectives.isEmpty;

  bool get isNotEmpty => !isEmpty;

  /// Parses a `downscale=` ratio string (`0.3`..`0.9` / `0.30`..`0.90`, step `0.05`)
  /// into an integer percentage (`30..90` step `5`), or `null` if invalid.
  static int? parseDownscalePct(String raw) {
    final match = RegExp(r'^0\.(\d{1,2})$').firstMatch(raw.trim());
    if (match == null) return null;
    final frac = match.group(1)!;
    final pct = frac.length == 1 ? int.parse(frac) * 10 : int.parse(frac);
    if (pct < 30 || pct > 90 || pct % 5 != 0) return null;
    return pct;
  }

  /// Formats an integer percentage (`30..90`) as a 2-decimal ratio (e.g. `0.75`).
  static String formatDownscaleRatio(int pct) {
    final clamped = pct.clamp(30, 90);
    return '0.${clamped.toString().padLeft(2, '0')}';
  }

  AppDirectives copyWith({
    int? gbe,
    bool clearGbe = false,
    int? dramMin,
    bool clearDramMin = false,
    bool? chargeBypass,
    bool clearChargeBypass = false,
    int? uclampMax,
    bool clearUclampMax = false,
    int? gentleCharge,
    bool clearGentleCharge = false,
    int? renderBoost,
    bool clearRenderBoost = false,
    int? fps,
    bool clearFps = false,
    bool? disableThermal,
    bool clearDisableThermal = false,
    bool? touchGameMode,
    bool clearTouchGameMode = false,
    bool? trimBg,
    bool clearTrimBg = false,
    int? gpuMin,
    bool clearGpuMin = false,
    int? gpuMax,
    bool clearGpuMax = false,
    int? gedKpi,
    bool clearGedKpi = false,
    int? downscalePct,
    bool clearDownscalePct = false,
    List<String>? extraDirectives,
  }) {
    return AppDirectives(
      gbe: clearGbe ? null : (gbe ?? this.gbe),
      dramMin: clearDramMin ? null : (dramMin ?? this.dramMin),
      chargeBypass:
          clearChargeBypass ? null : (chargeBypass ?? this.chargeBypass),
      uclampMax: clearUclampMax ? null : (uclampMax ?? this.uclampMax),
      gentleCharge:
          clearGentleCharge ? null : (gentleCharge ?? this.gentleCharge),
      renderBoost:
          clearRenderBoost ? null : (renderBoost ?? this.renderBoost),
      fps: clearFps ? null : (fps ?? this.fps),
      disableThermal:
          clearDisableThermal ? null : (disableThermal ?? this.disableThermal),
      touchGameMode:
          clearTouchGameMode ? null : (touchGameMode ?? this.touchGameMode),
      trimBg: clearTrimBg ? null : (trimBg ?? this.trimBg),
      gpuMin: clearGpuMin ? null : (gpuMin ?? this.gpuMin),
      gpuMax: clearGpuMax ? null : (gpuMax ?? this.gpuMax),
      gedKpi: clearGedKpi ? null : (gedKpi ?? this.gedKpi),
      downscalePct:
          clearDownscalePct ? null : (downscalePct ?? this.downscalePct),
      extraDirectives: extraDirectives ?? this.extraDirectives,
    );
  }

  /// Parses from a string list of directives e.g. ["gbe=1", "charge_bypass=on", "gentle_charge=500"]
  static AppDirectives fromParts(List<String> parts) {
    int? gbe;
    int? dramMin;
    bool? chargeBypass;
    int? uclampMax;
    int? gentleCharge;
    int? renderBoost;
    int? fps;
    bool? disableThermal;
    bool? touchGameMode;
    bool? trimBg;
    int? gpuMin;
    int? gpuMax;
    int? gedKpi;
    int? downscalePct;
    final extraDirectives = <String>[];

    for (final part in parts) {
      final raw = part.trim();
      final eq = raw.indexOf('=');
      if (eq < 1) continue;
      final k = raw.substring(0, eq).trim().toLowerCase();
      final v = raw.substring(eq + 1).trim().toLowerCase();

      if (k == 'gbe') {
        gbe = int.tryParse(v);
      } else if (k == 'dram_min') {
        dramMin = int.tryParse(v);
      } else if (k == 'charge_bypass') {
        chargeBypass = (v == 'on' || v == '1' || v == 'true');
      } else if (k == 'uclamp_max') {
        uclampMax = int.tryParse(v);
      } else if (k == 'gentle_charge') {
        gentleCharge = int.tryParse(v);
      } else if (k == 'render_boost') {
        renderBoost = int.tryParse(v);
      } else if (k == 'fps' || k == 'refresh') {
        fps = int.tryParse(v);
      } else if (k == 'thermal') {
        disableThermal = (v == 'off' || v == '0' || v == 'disable' || v == 'disabled');
      } else if (k == 'disable_thermal') {
        disableThermal = (v == 'true' || v == '1' || v == 'on');
      } else if (k == 'touch' || k == 'touch_boost') {
        touchGameMode = (v == 'game' || v == 'on' || v == '1' || v == 'true');
      } else if (k == 'trim_bg') {
        trimBg = (v == 'on' || v == '1' || v == 'true');
      } else if (k == 'gpu_min') {
        gpuMin = int.tryParse(v);
      } else if (k == 'gpu_max') {
        gpuMax = int.tryParse(v);
      } else if (k == 'ged_kpi') {
        final parsed = int.tryParse(v);
        if (parsed == -1 || parsed == 0 || parsed == 1) {
          gedKpi = parsed;
        } else {
          extraDirectives.add(raw);
        }
      } else if (k == 'downscale') {
        downscalePct = parseDownscalePct(v);
      } else {
        extraDirectives.add(raw);
      }
    }

    return AppDirectives(
      gbe: gbe,
      dramMin: dramMin,
      chargeBypass: chargeBypass,
      uclampMax: uclampMax,
      gentleCharge: gentleCharge,
      renderBoost: renderBoost,
      fps: fps,
      disableThermal: disableThermal,
      touchGameMode: touchGameMode,
      trimBg: trimBg,
      gpuMin: gpuMin,
      gpuMax: gpuMax,
      gedKpi: gedKpi,
      downscalePct: downscalePct,
      extraDirectives: extraDirectives,
    );
  }

  /// Formats directives into ";gbe=1;charge_bypass=on;gentle_charge=500" format
  String toConfString() {
    final list = <String>[];
    if (gbe != null) list.add('gbe=$gbe');
    if (dramMin != null) list.add('dram_min=$dramMin');
    if (chargeBypass != null) {
      list.add('charge_bypass=${chargeBypass! ? 'on' : 'off'}');
    }
    if (uclampMax != null) list.add('uclamp_max=$uclampMax');
    if (gentleCharge != null) list.add('gentle_charge=$gentleCharge');
    if (renderBoost != null) list.add('render_boost=$renderBoost');
    if (fps != null) list.add('fps=$fps');
    if (disableThermal != null) {
      list.add('thermal=${disableThermal! ? 'off' : 'on'}');
    }
    if (touchGameMode != null) {
      list.add('touch=${touchGameMode! ? 'game' : 'default'}');
    }
    if (trimBg != null) {
      list.add('trim_bg=${trimBg! ? 'on' : 'off'}');
    }
    if (gpuMin != null) list.add('gpu_min=$gpuMin');
    if (gpuMax != null) list.add('gpu_max=$gpuMax');
    if (gedKpi != null) list.add('ged_kpi=$gedKpi');
    if (downscalePct != null &&
        downscalePct! >= 30 &&
        downscalePct! <= 90 &&
        downscalePct! % 5 == 0) {
      list.add('downscale=${formatDownscaleRatio(downscalePct!)}');
    }
    list.addAll(extraDirectives);
    if (list.isEmpty) return '';
    return ';${list.join(';')}';
  }
}

class AppProfile {
  final AppInfo appInfo;
  final ProfileType? assignedProfile;
  final AppDirectives? directives;

  const AppProfile({
    required this.appInfo,
    this.assignedProfile,
    this.directives,
  });

  AppProfile copyWith({
    AppInfo? appInfo,
    ProfileType? assignedProfile,
    bool clearProfile = false,
    AppDirectives? directives,
    bool clearDirectives = false,
  }) {
    return AppProfile(
      appInfo: appInfo ?? this.appInfo,
      assignedProfile:
          clearProfile ? null : (assignedProfile ?? this.assignedProfile),
      directives:
          clearDirectives ? null : (directives ?? this.directives),
    );
  }

  bool get isConfigured => assignedProfile != null;
}
