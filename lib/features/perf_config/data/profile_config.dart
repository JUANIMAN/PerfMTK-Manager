// ── Core cluster config ───────────────────────────────────────────────────────

/// One entry in the CORE_CONFIG string, e.g. "cpu0:4:4".
class CoreClusterConfig {
  /// CPU id string, e.g. "cpu0", "cpu4", "cpu7".
  final String cpuId;

  /// Total cores in this cluster.
  final int totalCores;

  /// Cores kept online for this profile.
  final int onlineCores;

  const CoreClusterConfig({
    required this.cpuId,
    required this.totalCores,
    required this.onlineCores,
  });

  CoreClusterConfig copyWith({int? onlineCores}) {
    return CoreClusterConfig(
      cpuId: cpuId,
      totalCores: totalCores,
      onlineCores: (onlineCores ?? this.onlineCores).clamp(0, totalCores),
    );
  }

  /// Serialises back to "cpu0:4:4" format.
  String toConf() => '$cpuId:$totalCores:$onlineCores';

  /// Parses from "cpu0:4:4" format.
  static CoreClusterConfig fromString(String s) {
    final parts = s.split(':');
    if (parts.length < 3) {
      return CoreClusterConfig(cpuId: s, totalCores: 1, onlineCores: 1);
    }
    return CoreClusterConfig(
      cpuId: parts[0],
      totalCores: int.tryParse(parts[1]) ?? 1,
      onlineCores: int.tryParse(parts[2]) ?? 1,
    );
  }
}

// ── CPU config ────────────────────────────────────────────────────────────────

class CpuConfig {
  /// One governor name per policy cluster (space-separated in the file).
  final List<String> governors;

  /// Scheduler rate-limit in microseconds, one value per policy.
  /// A single value may be broadcast to all policies on older devices.
  final List<int> downRateLimitUs;
  final List<int> upRateLimitUs;
  final List<CoreClusterConfig> coreConfig;

  /// Maximum frequency per policy in KHz.
  final List<int> maxFreqs;

  /// Minimum frequency per policy in KHz.
  final List<int> minFreqs;

  /// Kernel EAS scheduler energy awareness (0=pure performance, 1=energy aware).
  final int? schedEnergyAware;

  /// Top-app latency sensitivity for zero-latency frequency ramp-up.
  final int? latencySensitive;

  /// CPU DMA latency constraint in microseconds (PM QoS).
  final int? cpuDmaLatencyUs;

  /// MediaTek Task Turbo feature bitmask.
  final int? taskTurboFeats;

  /// Xiaomi Metis scheduler performance mode.
  final int? metisPerfMode;

  const CpuConfig({
    required this.governors,
    required this.downRateLimitUs,
    required this.upRateLimitUs,
    required this.coreConfig,
    required this.maxFreqs,
    required this.minFreqs,
    this.schedEnergyAware,
    this.latencySensitive,
    this.cpuDmaLatencyUs,
    this.taskTurboFeats,
    this.metisPerfMode,
  });

  CpuConfig copyWith({
    List<String>? governors,
    List<int>? downRateLimitUs,
    List<int>? upRateLimitUs,
    List<CoreClusterConfig>? coreConfig,
    List<int>? maxFreqs,
    List<int>? minFreqs,
    int? schedEnergyAware,
    int? latencySensitive,
    int? cpuDmaLatencyUs,
    int? taskTurboFeats,
    int? metisPerfMode,
  }) {
    return CpuConfig(
      governors: governors ?? this.governors,
      downRateLimitUs: downRateLimitUs ?? this.downRateLimitUs,
      upRateLimitUs: upRateLimitUs ?? this.upRateLimitUs,
      coreConfig: coreConfig ?? this.coreConfig,
      maxFreqs: maxFreqs ?? this.maxFreqs,
      minFreqs: minFreqs ?? this.minFreqs,
      schedEnergyAware: schedEnergyAware ?? this.schedEnergyAware,
      latencySensitive: latencySensitive ?? this.latencySensitive,
      cpuDmaLatencyUs: cpuDmaLatencyUs ?? this.cpuDmaLatencyUs,
      taskTurboFeats: taskTurboFeats ?? this.taskTurboFeats,
      metisPerfMode: metisPerfMode ?? this.metisPerfMode,
    );
  }

  // ── Serialisation helpers ─────────────────────────────────────────────────

  String get governorString => governors.join(' ');
  String get maxFreqString => maxFreqs.join(' ');
  String get minFreqString => minFreqs.join(' ');
  String get coreConfigString => coreConfig.map((c) => c.toConf()).join('|');
  String get downRateLimitString => downRateLimitUs.join(' ');
  String get upRateLimitString => upRateLimitUs.join(' ');
}

// ── UCLAMP config ─────────────────────────────────────────────────────────────

class UclampConfig {
  final int uclampMinTopApp;
  final int uclampMaxTopApp;
  final int uclampMinFg;
  final int uclampMaxFg;

  /// Optional raw uclamp values in 0..1024 scale (override percentage when set).
  final int? uclampMinTopAppU1024;
  final int? uclampMaxTopAppU1024;
  final int? uclampMinFgU1024;
  final int? uclampMaxFgU1024;

  const UclampConfig({
    this.uclampMinTopApp = 0,
    this.uclampMaxTopApp = 100,
    this.uclampMinFg = 0,
    this.uclampMaxFg = 100,
    this.uclampMinTopAppU1024,
    this.uclampMaxTopAppU1024,
    this.uclampMinFgU1024,
    this.uclampMaxFgU1024,
  });

  UclampConfig copyWith({
    int? uclampMinTopApp,
    int? uclampMaxTopApp,
    int? uclampMinFg,
    int? uclampMaxFg,
    int? uclampMinTopAppU1024,
    int? uclampMaxTopAppU1024,
    int? uclampMinFgU1024,
    int? uclampMaxFgU1024,
  }) {
    return UclampConfig(
      uclampMinTopApp: uclampMinTopApp ?? this.uclampMinTopApp,
      uclampMaxTopApp: uclampMaxTopApp ?? this.uclampMaxTopApp,
      uclampMinFg: uclampMinFg ?? this.uclampMinFg,
      uclampMaxFg: uclampMaxFg ?? this.uclampMaxFg,
      uclampMinTopAppU1024: uclampMinTopAppU1024 ?? this.uclampMinTopAppU1024,
      uclampMaxTopAppU1024: uclampMaxTopAppU1024 ?? this.uclampMaxTopAppU1024,
      uclampMinFgU1024: uclampMinFgU1024 ?? this.uclampMinFgU1024,
      uclampMaxFgU1024: uclampMaxFgU1024 ?? this.uclampMaxFgU1024,
    );
  }
}

// ── GPU config ────────────────────────────────────────────────────────────────

class GpuConfig {
  /// Fixed GPU frequency in Hz, or -1 to let the driver choose (DVFS enabled).
  final int gpuFreq;
  final String gpuGovernor;
  final int gedDvfsMargin;
  final int gedLoadingStep;
  final int gedBoostLevel;

  /// Dynamic GPU DVFS bottom floor in KHz (e.g. 650000 for 650MHz).
  final int? gpuMinFreq;

  /// Dynamic GPU DVFS ceiling in KHz (e.g. 1400000 for 1400MHz).
  final int? gpuMaxFreq;

  /// MediaTek GED Smart Boost policy (0=disabled, 1=enabled).
  final int gedSmartBoost;

  /// MediaTek GED Boost Enable (0=disabled, 1=enabled).
  final int gedBoostEnable;

  /// MediaTek GED KPI Enable (-1=auto/stock, 0=disabled, 1=enabled).
  final int gedKpiEnable;

  const GpuConfig({
    required this.gpuFreq,
    required this.gpuGovernor,
    this.gedDvfsMargin = -1,
    this.gedLoadingStep = -1,
    this.gedBoostLevel = -1,
    this.gpuMinFreq,
    this.gpuMaxFreq,
    this.gedSmartBoost = -1,
    this.gedBoostEnable = -1,
    this.gedKpiEnable = -1,
  });

  bool get isDvfsEnabled => gpuFreq == -1;

  GpuConfig copyWith({
    int? gpuFreq,
    String? gpuGovernor,
    int? gedDvfsMargin,
    int? gedLoadingStep,
    int? gedBoostLevel,
    int? gpuMinFreq,
    int? gpuMaxFreq,
    int? gedSmartBoost,
    int? gedBoostEnable,
    int? gedKpiEnable,
  }) {
    return GpuConfig(
      gpuFreq: gpuFreq ?? this.gpuFreq,
      gpuGovernor: gpuGovernor ?? this.gpuGovernor,
      gedDvfsMargin: gedDvfsMargin ?? this.gedDvfsMargin,
      gedLoadingStep: gedLoadingStep ?? this.gedLoadingStep,
      gedBoostLevel: gedBoostLevel ?? this.gedBoostLevel,
      gpuMinFreq: gpuMinFreq ?? this.gpuMinFreq,
      gpuMaxFreq: gpuMaxFreq ?? this.gpuMaxFreq,
      gedSmartBoost: gedSmartBoost ?? this.gedSmartBoost,
      gedBoostEnable: gedBoostEnable ?? this.gedBoostEnable,
      gedKpiEnable: gedKpiEnable ?? this.gedKpiEnable,
    );
  }
}

// ── DEVFREQ config ────────────────────────────────────────────────────────────

class DevfreqConfig {
  final String dvfGovernor;
  final int dvfMinFreq;
  final int dvfMaxFreq;

  /// DVFSRC Interconnect Turbo QoS (1=enabled, 0=disabled, -1=auto/default).
  final int dvfsrcTurboQos;

  /// DVFSRC forced Vcore OPP index (optional daemon key in [DVFSRC]).
  final int? forceVcoreOpp;

  const DevfreqConfig({
    required this.dvfGovernor,
    this.dvfMinFreq = 0,
    this.dvfMaxFreq = 0,
    this.dvfsrcTurboQos = -1,
    this.forceVcoreOpp,
  });

  DevfreqConfig copyWith({
    String? dvfGovernor,
    int? dvfMinFreq,
    int? dvfMaxFreq,
    int? dvfsrcTurboQos,
    int? forceVcoreOpp,
  }) =>
      DevfreqConfig(
        dvfGovernor: dvfGovernor ?? this.dvfGovernor,
        dvfMinFreq: dvfMinFreq ?? this.dvfMinFreq,
        dvfMaxFreq: dvfMaxFreq ?? this.dvfMaxFreq,
        dvfsrcTurboQos: dvfsrcTurboQos ?? this.dvfsrcTurboQos,
        forceVcoreOpp: forceVcoreOpp ?? this.forceVcoreOpp,
      );
}

// ── UFS config ────────────────────────────────────────────────────────────────

class UfsConfig {
  final String ufsGovernor;

  /// 0 = max clock locked (clkscale disabled), 1 = dynamic clock scaling enabled.
  final int ufsClkEnable;

  /// 0 = clock gating disabled (low latency), 1 = clock gating enabled, -1 = auto.
  final int clkgateEnable;

  /// Delay in ms before clock gating on idle (-1 = auto).
  final int clkgateDelayMs;

  /// 1 = UFS WriteBooster enabled, 0 = disabled, -1 = auto.
  final int writeBooster;

  const UfsConfig({
    required this.ufsGovernor,
    required this.ufsClkEnable,
    this.clkgateEnable = -1,
    this.clkgateDelayMs = -1,
    this.writeBooster = -1,
  });

  UfsConfig copyWith({
    String? ufsGovernor,
    int? ufsClkEnable,
    int? clkgateEnable,
    int? clkgateDelayMs,
    int? writeBooster,
  }) {
    return UfsConfig(
      ufsGovernor: ufsGovernor ?? this.ufsGovernor,
      ufsClkEnable: ufsClkEnable ?? this.ufsClkEnable,
      clkgateEnable: clkgateEnable ?? this.clkgateEnable,
      clkgateDelayMs: clkgateDelayMs ?? this.clkgateDelayMs,
      writeBooster: writeBooster ?? this.writeBooster,
    );
  }
}

// ── FPSGO config ──────────────────────────────────────────────────────────────

class FpsgoConfig {
  /// 0 = off, 1 = on, 2 = free (default).
  final int forceOnOff;

  /// 0 = disabled, 1 = enabled.
  final int boostTa;

  final int fbtBhrOpp;

  /// Frame drop rescue mechanism (-1=auto/native, 0=disabled, 1=enabled).
  final int rescueEnable;

  /// Ultra aggressive rescue for heavy frame drops (-1=auto/native, 0=disabled, 1=enabled).
  final int ultraRescue;

  /// CPU mask for heavy frame rescue (e.g. 240 = 0xF0 Big/Prime cores, 255 = all).
  final int cpumaskHeavy;

  /// MediaTek FBT filter minimum factor.
  final int filterFKmin;

  /// Floor bound frequency index.
  final int floorBound;

  /// Aggressive down-throttling clamp suppression (0=unthrottled, 1=throttled).
  final int downThrottle;

  /// Rescue target percentage boost.
  final int rescuePercent;

  /// Rescue enhance factor.
  final int rescueEnhanceF;

  /// FSTB Quantile pacing (50=Standard/Median, 95=P95 Smooth, 99=P99 Ultra).
  final int fstbTuneQuantile;

  /// FPSGO BLC boost level.
  final int? blcBoost;

  /// FPSGO bypass non-SurfaceFlinger threads toggle.
  final int? bypassNonSf;

  const FpsgoConfig({
    required this.forceOnOff,
    required this.boostTa,
    this.fbtBhrOpp = 0,
    this.rescueEnable = -1,
    this.ultraRescue = -1,
    this.cpumaskHeavy = 255,
    this.filterFKmin = 0,
    this.floorBound = 0,
    this.downThrottle = 0,
    this.rescuePercent = 0,
    this.rescueEnhanceF = 0,
    this.fstbTuneQuantile = 50,
    this.blcBoost,
    this.bypassNonSf,
  });

  FpsgoConfig copyWith({
    int? forceOnOff,
    int? boostTa,
    int? fbtBhrOpp,
    int? rescueEnable,
    int? ultraRescue,
    int? cpumaskHeavy,
    int? filterFKmin,
    int? floorBound,
    int? downThrottle,
    int? rescuePercent,
    int? rescueEnhanceF,
    int? fstbTuneQuantile,
    int? blcBoost,
    int? bypassNonSf,
  }) {
    return FpsgoConfig(
      forceOnOff: forceOnOff ?? this.forceOnOff,
      boostTa: boostTa ?? this.boostTa,
      fbtBhrOpp: fbtBhrOpp ?? this.fbtBhrOpp,
      rescueEnable: rescueEnable ?? this.rescueEnable,
      ultraRescue: ultraRescue ?? this.ultraRescue,
      cpumaskHeavy: cpumaskHeavy ?? this.cpumaskHeavy,
      filterFKmin: filterFKmin ?? this.filterFKmin,
      floorBound: floorBound ?? this.floorBound,
      downThrottle: downThrottle ?? this.downThrottle,
      rescuePercent: rescuePercent ?? this.rescuePercent,
      rescueEnhanceF: rescueEnhanceF ?? this.rescueEnhanceF,
      fstbTuneQuantile: fstbTuneQuantile ?? this.fstbTuneQuantile,
      blcBoost: blcBoost ?? this.blcBoost,
      bypassNonSf: bypassNonSf ?? this.bypassNonSf,
    );
  }
}

// ── GBE (Game Turbo / MAGT) config ──────────────────────────────────────────

class GbeConfig {
  final int gbeEnable;
  final int gbeThrmHdrm;
  final int magtCurrentAvg;
  final int magtCurrentMax;
  final int magtFpsdropThrs;

  const GbeConfig({
    this.gbeEnable = 1,
    this.gbeThrmHdrm = 20,
    this.magtCurrentAvg = 0,
    this.magtCurrentMax = 0,
    this.magtFpsdropThrs = 0,
  });

  GbeConfig copyWith({
    int? gbeEnable,
    int? gbeThrmHdrm,
    int? magtCurrentAvg,
    int? magtCurrentMax,
    int? magtFpsdropThrs,
  }) {
    return GbeConfig(
      gbeEnable: gbeEnable ?? this.gbeEnable,
      gbeThrmHdrm: gbeThrmHdrm ?? this.gbeThrmHdrm,
      magtCurrentAvg: magtCurrentAvg ?? this.magtCurrentAvg,
      magtCurrentMax: magtCurrentMax ?? this.magtCurrentMax,
      magtFpsdropThrs: magtFpsdropThrs ?? this.magtFpsdropThrs,
    );
  }
}

// ── THERMAL & CHARGE config ───────────────────────────────────────────────────

class ChargeThermalConfig {
  final bool bypassChargeThrottle;
  final bool hardwareChargeBypass;
  final bool unlockFpsThermal;
  final int batteryTempLimit;
  final int bypassMinBattPct;

  /// Gentle charging current in mA (e.g. 500 = 500mA gentle charging, 0 = unrestricted).
  final int gentleChargeMa;

  /// Maximum charging current ceiling in mA (0 = unrestricted).
  final int maxChargeMa;

  /// Battery care cut-off toggle.
  final bool batteryCareEnabled;

  /// Battery care charge limit percentage (e.g. 80).
  final int batteryCareLimit;

  /// Temporarily disable OEM thermal throttling services for sustained performance.
  final bool disableThermalServices;

  const ChargeThermalConfig({
    this.bypassChargeThrottle = false,
    this.hardwareChargeBypass = false,
    this.unlockFpsThermal = false,
    this.batteryTempLimit = 48,
    this.bypassMinBattPct = 20,
    this.gentleChargeMa = 0,
    this.maxChargeMa = 0,
    this.batteryCareEnabled = false,
    this.batteryCareLimit = 80,
    this.disableThermalServices = false,
  });

  ChargeThermalConfig copyWith({
    bool? bypassChargeThrottle,
    bool? hardwareChargeBypass,
    bool? unlockFpsThermal,
    int? batteryTempLimit,
    int? bypassMinBattPct,
    int? gentleChargeMa,
    int? maxChargeMa,
    bool? batteryCareEnabled,
    int? batteryCareLimit,
    bool? disableThermalServices,
  }) {
    return ChargeThermalConfig(
      bypassChargeThrottle: bypassChargeThrottle ?? this.bypassChargeThrottle,
      hardwareChargeBypass: hardwareChargeBypass ?? this.hardwareChargeBypass,
      unlockFpsThermal: unlockFpsThermal ?? this.unlockFpsThermal,
      batteryTempLimit: batteryTempLimit ?? this.batteryTempLimit,
      bypassMinBattPct: bypassMinBattPct ?? this.bypassMinBattPct,
      gentleChargeMa: gentleChargeMa ?? this.gentleChargeMa,
      maxChargeMa: maxChargeMa ?? this.maxChargeMa,
      batteryCareEnabled: batteryCareEnabled ?? this.batteryCareEnabled,
      batteryCareLimit: batteryCareLimit ?? this.batteryCareLimit,
      disableThermalServices:
          disableThermalServices ?? this.disableThermalServices,
    );
  }
}

// ── TOUCH (Digitizer Booster) config ──────────────────────────────────────────

class TouchConfig {
  final bool gameMode;
  final bool thpSmooth;
  final int touchDownThreshold;
  final int touchMoveThreshold;
  final bool sensorBoost;

  const TouchConfig({
    this.gameMode = false,
    this.thpSmooth = false,
    this.touchDownThreshold = 0,
    this.touchMoveThreshold = 0,
    this.sensorBoost = false,
  });

  TouchConfig copyWith({
    bool? gameMode,
    bool? thpSmooth,
    int? touchDownThreshold,
    int? touchMoveThreshold,
    bool? sensorBoost,
  }) {
    return TouchConfig(
      gameMode: gameMode ?? this.gameMode,
      thpSmooth: thpSmooth ?? this.thpSmooth,
      touchDownThreshold: touchDownThreshold ?? this.touchDownThreshold,
      touchMoveThreshold: touchMoveThreshold ?? this.touchMoveThreshold,
      sensorBoost: sensorBoost ?? this.sensorBoost,
    );
  }
}

// ── VM (Virtual Memory / ZRAM / MGLRU) config ────────────────────────────────

class VmConfig {
  final int swappiness;
  final int statInterval;
  final int watermarkScaleFactor;
  final bool mglru;
  final int mglruMinTtlMs;
  final int compactionProactiveness;
  final int vfsCachePressure;
  final int schedSchedstats;

  const VmConfig({
    this.swappiness = 100,
    this.statInterval = 5,
    this.watermarkScaleFactor = 100,
    this.mglru = true,
    this.mglruMinTtlMs = 0,
    this.compactionProactiveness = 0,
    this.vfsCachePressure = 80,
    this.schedSchedstats = 0,
  });

  VmConfig copyWith({
    int? swappiness,
    int? statInterval,
    int? watermarkScaleFactor,
    bool? mglru,
    int? mglruMinTtlMs,
    int? compactionProactiveness,
    int? vfsCachePressure,
    int? schedSchedstats,
  }) {
    return VmConfig(
      swappiness: swappiness ?? this.swappiness,
      statInterval: statInterval ?? this.statInterval,
      watermarkScaleFactor: watermarkScaleFactor ?? this.watermarkScaleFactor,
      mglru: mglru ?? this.mglru,
      mglruMinTtlMs: mglruMinTtlMs ?? this.mglruMinTtlMs,
      compactionProactiveness:
          compactionProactiveness ?? this.compactionProactiveness,
      vfsCachePressure: vfsCachePressure ?? this.vfsCachePressure,
      schedSchedstats: schedSchedstats ?? this.schedSchedstats,
    );
  }
}

// ── Root profile config ───────────────────────────────────────────────────────

class ProfileConfig {
  final int? configSchemaVersion;
  final CpuConfig cpu;
  final UclampConfig uclamp;
  final GpuConfig gpu;
  final DevfreqConfig devfreq;
  final UfsConfig ufs;
  final FpsgoConfig fpsgo;
  final GbeConfig gbe;
  final ChargeThermalConfig chargeThermal;
  final int refreshRate;
  final TouchConfig touch;
  final VmConfig vm;
  final Map<String, Map<String, String>> extraSections;
  final Map<String, Map<String, String>> extraSectionKeys;

  const ProfileConfig({
    this.configSchemaVersion,
    required this.cpu,
    this.uclamp = const UclampConfig(),
    required this.gpu,
    required this.devfreq,
    required this.ufs,
    required this.fpsgo,
    this.gbe = const GbeConfig(),
    this.chargeThermal = const ChargeThermalConfig(),
    this.refreshRate = 0,
    this.touch = const TouchConfig(),
    this.vm = const VmConfig(),
    this.extraSections = const {},
    this.extraSectionKeys = const {},
  });

  ProfileConfig copyWith({
    int? configSchemaVersion,
    CpuConfig? cpu,
    UclampConfig? uclamp,
    GpuConfig? gpu,
    DevfreqConfig? devfreq,
    UfsConfig? ufs,
    FpsgoConfig? fpsgo,
    GbeConfig? gbe,
    ChargeThermalConfig? chargeThermal,
    int? refreshRate,
    TouchConfig? touch,
    VmConfig? vm,
    Map<String, Map<String, String>>? extraSections,
    Map<String, Map<String, String>>? extraSectionKeys,
  }) {
    return ProfileConfig(
      configSchemaVersion: configSchemaVersion ?? this.configSchemaVersion,
      cpu: cpu ?? this.cpu,
      uclamp: uclamp ?? this.uclamp,
      gpu: gpu ?? this.gpu,
      devfreq: devfreq ?? this.devfreq,
      ufs: ufs ?? this.ufs,
      fpsgo: fpsgo ?? this.fpsgo,
      gbe: gbe ?? this.gbe,
      chargeThermal: chargeThermal ?? this.chargeThermal,
      refreshRate: refreshRate ?? this.refreshRate,
      touch: touch ?? this.touch,
      vm: vm ?? this.vm,
      extraSections: extraSections ?? this.extraSections,
      extraSectionKeys: extraSectionKeys ?? this.extraSectionKeys,
    );
  }
}
