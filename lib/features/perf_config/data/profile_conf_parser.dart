import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/perf_config/data/profile_config.dart';

/// Pure Dart parser and serializer for PerfMTK profile configurations (*.conf).
class ProfileConfParser {
  const ProfileConfParser._();

  /// Parses the raw string contents of a profile configuration file into [ProfileConfig].
  static ProfileConfig parse(
    String content, {
    bool gpuFreqInKHz = true,
    String gpuType = 'gpufreqv2',
  }) {
    final sections = <String, Map<String, String>>{};
    var currentSection = '';
    var hasSeenSection = false;
    int? configSchemaVersion;

    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      if (line.startsWith('[') && line.endsWith(']')) {
        hasSeenSection = true;
        final name = line.substring(1, line.length - 1).trim();
        currentSection = name;
        if (name.isNotEmpty) {
          sections.putIfAbsent(currentSection, () => {});
        }
        continue;
      }

      final eq = line.indexOf('=');
      if (eq < 1) continue;
      final key = line.substring(0, eq).trim();
      var value = line.substring(eq + 1).trim();
      if (value.length >= 2 &&
          ((value.startsWith('"') && value.endsWith('"')) ||
              (value.startsWith("'") && value.endsWith("'")))) {
        value = value.substring(1, value.length - 1);
      }

      if (currentSection.isEmpty) {
        if (!hasSeenSection && key == 'CONFIG_SCHEMA_VERSION') {
          configSchemaVersion = int.tryParse(value);
        }
        continue;
      }
      sections[currentSection]![key] = value;
    }

    final cpu = sections.remove('CPU') ?? {};
    final uclamp = sections.remove('UCLAMP') ?? {};
    final gpu = sections.remove('GPU') ?? {};
    final gedSection = sections['GED'];
    final gedKpiRaw = gpu['GED_KPI_ENABLE'] ?? gedSection?['GED_KPI_ENABLE'];
    if (gedSection != null) {
      gedSection.remove('GED_KPI_ENABLE');
      if (gedSection.isEmpty) {
        sections.remove('GED');
      }
    }
    final devfreq = sections.remove('DEVFREQ') ?? {};
    final dvfsrc = sections.remove('DVFSRC') ?? {};
    final ufs = sections.remove('UFS') ?? {};
    final fpsgo = sections.remove('FPSGO') ?? {};
    final gbe = sections.remove('GBE') ?? {};
    final chargeThermal = sections.remove('THERMAL_CHARGE') ?? {};
    final display = sections.remove('DISPLAY') ?? {};
    final touch = sections.remove('TOUCH') ?? {};
    sections.remove('THERMAL_GUARDIAN');
    sections.remove('GUARDIAN');
    final vm = sections.remove('VM') ?? sections.remove('MEMORY') ?? {};

    Map<String, String> remaining(Map<String, String> src, Set<String> known) {
      final out = <String, String>{};
      for (final e in src.entries) {
        if (!known.contains(e.key)) {
          out[e.key] = e.value;
        }
      }
      return out;
    }

    final extraSectionKeys = <String, Map<String, String>>{};
    void collectExtra(String section, Map<String, String> src, Set<String> known) {
      final rem = remaining(src, known);
      if (rem.isNotEmpty) {
        extraSectionKeys[section] = rem;
      }
    }

    collectExtra('CPU', cpu, const {
      'GOVERNOR',
      'DOWN_RATE_LIMIT_US',
      'UP_RATE_LIMIT_US',
      'CORE_CONFIG',
      'MAX_FREQS',
      'MIN_FREQS',
      'SCHED_ENERGY_AWARE',
      'EAS_SCHED_ENERGY_AWARE',
      'LATENCY_SENSITIVE',
      'CPU_DMA_LATENCY_US',
      'TASK_TURBO_FEATS',
      'METIS_PERF_MODE',
    });
    collectExtra('UCLAMP', uclamp, const {
      'UCLAMP_MIN_TOP_APP',
      'UCLAMP_MAX_TOP_APP',
      'UCLAMP_MIN_FG',
      'UCLAMP_MAX_FG',
      'UCLAMP_MIN_TOP_APP_U1024',
      'UCLAMP_MAX_TOP_APP_U1024',
      'UCLAMP_MIN_FG_U1024',
      'UCLAMP_MAX_FG_U1024',
      'LATENCY_SENSITIVE',
    });
    collectExtra('GPU', gpu, const {
      'GPU_FREQ',
      'GPU_MIN_FREQ',
      'GPU_MAX_FREQ',
      'GPU_GOVERNOR',
      'GED_DVFS_MARGIN',
      'GED_LOADING_STEP',
      'GED_BOOST_LEVEL',
      'GED_SMART_BOOST',
      'GED_BOOST_ENABLE',
      'GED_KPI_ENABLE',
    });
    collectExtra('DEVFREQ', devfreq, const {
      'DVF_GOVERNOR',
      'DVF_MIN_FREQ',
      'DVF_MAX_FREQ',
      'TURBO_QOS',
    });
    collectExtra('DVFSRC', dvfsrc, const {
      'TURBO_QOS',
      'REQ_DDR_OPP',
      'FORCE_VCORE_OPP',
    });
    collectExtra('UFS', ufs, const {
      'UFS_GOVERNOR',
      'UFS_CLK_ENABLE',
      'CLKGATE_ENABLE',
      'UFS_CLKGATE_ENABLE',
      'CLKGATE_DELAY_MS',
      'UFS_CLKGATE_DELAY_MS',
      'WRITE_BOOSTER',
      'UFS_WRITE_BOOSTER',
    });
    collectExtra('FPSGO', fpsgo, const {
      'FORCE_ONOFF',
      'BOOST_TA',
      'FBT_BHR_OPP',
      'RESCUE_ENABLE',
      'ULTRA_RESCUE',
      'CPUMASK_HEAVY',
      'FILTER_F_KMIN',
      'FLOOR_BOUND',
      'DOWN_THROTTLE',
      'RESCUE_PERCENT',
      'RESCUE_ENHANCE_F',
      'FSTB_TUNE_QUANTILE',
      'BLC_BOOST',
      'BYPASS_NON_SF',
    });
    collectExtra('GBE', gbe, const {
      'GBE_ENABLE',
      'GBE_THRM_HDRM',
      'MAGT_CURRENT_AVG',
      'MAGT_CURRENT_MAX',
      'MAGT_FPSDROP_THRS',
    });
    collectExtra('THERMAL_CHARGE', chargeThermal, const {
      'BYPASS_CHARGE_THROTTLE',
      'HARDWARE_CHARGE_BYPASS',
      'GENTLE_CHARGE_MA',
      'MAX_CHARGE_MA',
      'UNLOCK_FPS_THERMAL',
      'BATTERY_TEMP_LIMIT',
      'BYPASS_MIN_BATT_PCT',
      'BATTERY_CARE_ENABLED',
      'BATTERY_CARE_LIMIT',
      'DISABLE_THERMAL_SERVICES',
    });
    collectExtra('DISPLAY', display, const {
      'REFRESH_RATE',
      'FPS',
    });
    collectExtra('VM', vm, const {
      'SWAPPINESS',
      'STAT_INTERVAL',
      'WATERMARK_SCALE_FACTOR',
      'WMARK_SCALE',
      'MGLRU',
      'MGLRU_ENABLED',
      'MGLRU_MIN_TTL_MS',
      'COMPACTION_PROACTIVENESS',
      'VFS_CACHE_PRESSURE',
      'SCHED_SCHEDSTATS',
    });
    collectExtra('TOUCH', touch, const {
      'GAME_MODE',
      'THP_SMOOTH',
      'TOUCH_DOWN_THRESHOLD',
      'TOUCH_DOWNTHD',
      'TOUCH_MOVE_THRESHOLD',
      'TOUCH_MOVETHD',
      'SENSOR_BOOST',
    });

    // CORE_CONFIG: "cpu0:4:4|cpu4:3:2|cpu7:1:0"
    final coreConfigStr = (cpu['CORE_CONFIG'] ?? '').trim();
    final clusters = (coreConfigStr.isEmpty || coreConfigStr == 'auto')
        ? <CoreClusterConfig>[]
        : coreConfigStr
            .split('|')
            .where((s) => s.isNotEmpty && s.trim() != 'auto')
            .map(CoreClusterConfig.fromString)
            .toList();

    final downList = parseNonNegativeIntList(cpu['DOWN_RATE_LIMIT_US']);
    final upList = parseNonNegativeIntList(cpu['UP_RATE_LIMIT_US']);

    final gpuDvfsSentinel = (gpuType == 'gpufreq') ? 0 : -1;
    int rawGpuFreq = int.tryParse(gpu['GPU_FREQ'] ?? '') ?? gpuDvfsSentinel;
    if (rawGpuFreq == gpuDvfsSentinel || rawGpuFreq <= 0) {
      rawGpuFreq = -1;
    } else if (!gpuFreqInKHz) {
      rawGpuFreq = rawGpuFreq ~/ 1000;
    }

    final bypassCharge =
        chargeThermal['BYPASS_CHARGE_THROTTLE']?.toLowerCase() == 'true' ||
        chargeThermal['BYPASS_CHARGE_THROTTLE'] == '1';
    final hwChargeBypass =
        chargeThermal['HARDWARE_CHARGE_BYPASS']?.toLowerCase() == 'true' ||
        chargeThermal['HARDWARE_CHARGE_BYPASS'] == '1';
    final unlockFps =
        chargeThermal['UNLOCK_FPS_THERMAL']?.toLowerCase() == 'true' ||
        chargeThermal['UNLOCK_FPS_THERMAL'] == '1';
    final bypassMinBatt =
        int.tryParse(chargeThermal['BYPASS_MIN_BATT_PCT'] ?? '') ?? 20;

    final schedEnergyAware = int.tryParse(
      cpu['SCHED_ENERGY_AWARE'] ?? cpu['EAS_SCHED_ENERGY_AWARE'] ?? '',
    );
    final latencySensitive = int.tryParse(
      cpu['LATENCY_SENSITIVE'] ?? uclamp['LATENCY_SENSITIVE'] ?? '',
    );
    final rawRefreshRate =
        int.tryParse(display['REFRESH_RATE'] ?? display['FPS'] ?? '') ?? 0;
    final refreshRate =
        rawRefreshRate <= 0 ? 0 : rawRefreshRate.clamp(30, 240);

    final touchGameMode =
        touch['GAME_MODE']?.toLowerCase() == 'true' ||
        touch['GAME_MODE'] == '1';
    final touchThpSmooth =
        touch['THP_SMOOTH']?.toLowerCase() == 'true' ||
        touch['THP_SMOOTH'] == '1';

    return ProfileConfig(
      configSchemaVersion: configSchemaVersion,
      cpu: CpuConfig(
        governors: parseStrList(cpu['GOVERNOR']),
        downRateLimitUs: downList.isEmpty ? [1000] : downList,
        upRateLimitUs: upList.isEmpty ? [1000] : upList,
        coreConfig: clusters,
        maxFreqs: parseIntList(cpu['MAX_FREQS']),
        minFreqs: parseIntList(cpu['MIN_FREQS']),
        schedEnergyAware: schedEnergyAware,
        latencySensitive: latencySensitive,
        cpuDmaLatencyUs: int.tryParse(cpu['CPU_DMA_LATENCY_US'] ?? ''),
        taskTurboFeats: int.tryParse(cpu['TASK_TURBO_FEATS'] ?? ''),
        metisPerfMode: int.tryParse(cpu['METIS_PERF_MODE'] ?? ''),
      ),
      uclamp: UclampConfig(
        uclampMinTopApp:
            int.tryParse(uclamp['UCLAMP_MIN_TOP_APP'] ?? '') ?? 0,
        uclampMaxTopApp:
            int.tryParse(uclamp['UCLAMP_MAX_TOP_APP'] ?? '') ?? 100,
        uclampMinFg: int.tryParse(uclamp['UCLAMP_MIN_FG'] ?? '') ?? 0,
        uclampMaxFg: int.tryParse(uclamp['UCLAMP_MAX_FG'] ?? '') ?? 100,
        uclampMinTopAppU1024:
            int.tryParse(uclamp['UCLAMP_MIN_TOP_APP_U1024'] ?? ''),
        uclampMaxTopAppU1024:
            int.tryParse(uclamp['UCLAMP_MAX_TOP_APP_U1024'] ?? ''),
        uclampMinFgU1024: int.tryParse(uclamp['UCLAMP_MIN_FG_U1024'] ?? ''),
        uclampMaxFgU1024: int.tryParse(uclamp['UCLAMP_MAX_FG_U1024'] ?? ''),
      ),
      gpu: GpuConfig(
        gpuFreq: rawGpuFreq,
        gpuGovernor: gpu['GPU_GOVERNOR'] ?? 'userspace',
        gedDvfsMargin: int.tryParse(gpu['GED_DVFS_MARGIN'] ?? '') ?? -1,
        gedLoadingStep: int.tryParse(gpu['GED_LOADING_STEP'] ?? '') ?? -1,
        gedBoostLevel: int.tryParse(gpu['GED_BOOST_LEVEL'] ?? '') ?? -1,
        gpuMinFreq: int.tryParse(gpu['GPU_MIN_FREQ'] ?? ''),
        gpuMaxFreq: int.tryParse(gpu['GPU_MAX_FREQ'] ?? ''),
        gedSmartBoost: int.tryParse(gpu['GED_SMART_BOOST'] ?? '') ?? -1,
        gedBoostEnable: int.tryParse(gpu['GED_BOOST_ENABLE'] ?? '') ?? -1,
        gedKpiEnable: _parseGedKpi(gedKpiRaw),
      ),
      devfreq: DevfreqConfig(
        dvfGovernor: devfreq['DVF_GOVERNOR'] ?? 'userspace',
        dvfMinFreq: int.tryParse(devfreq['DVF_MIN_FREQ'] ?? '') ?? 0,
        dvfMaxFreq: int.tryParse(devfreq['DVF_MAX_FREQ'] ?? '') ?? 0,
        dvfsrcTurboQos: int.tryParse(dvfsrc['TURBO_QOS'] ?? devfreq['TURBO_QOS'] ?? '') ?? -1,
        forceVcoreOpp: int.tryParse(dvfsrc['FORCE_VCORE_OPP'] ?? ''),
      ),
      ufs: UfsConfig(
        ufsGovernor: ufs['UFS_GOVERNOR'] ?? 'simple_ondemand',
        ufsClkEnable: int.tryParse(ufs['UFS_CLK_ENABLE'] ?? '') ?? 1,
        clkgateEnable: int.tryParse(
          ufs['CLKGATE_ENABLE'] ?? ufs['UFS_CLKGATE_ENABLE'] ?? '',
        ) ?? -1,
        clkgateDelayMs: int.tryParse(
          ufs['CLKGATE_DELAY_MS'] ?? ufs['UFS_CLKGATE_DELAY_MS'] ?? '',
        ) ?? -1,
        writeBooster: int.tryParse(
          ufs['WRITE_BOOSTER'] ?? ufs['UFS_WRITE_BOOSTER'] ?? '',
        ) ?? -1,
      ),
      fpsgo: FpsgoConfig(
        forceOnOff: int.tryParse(fpsgo['FORCE_ONOFF'] ?? '') ?? 2,
        boostTa: int.tryParse(fpsgo['BOOST_TA'] ?? '') ?? 0,
        fbtBhrOpp: int.tryParse(fpsgo['FBT_BHR_OPP'] ?? '') ?? 0,
        rescueEnable: int.tryParse(fpsgo['RESCUE_ENABLE'] ?? '') ?? -1,
        ultraRescue: int.tryParse(fpsgo['ULTRA_RESCUE'] ?? '') ?? -1,
        cpumaskHeavy: int.tryParse(fpsgo['CPUMASK_HEAVY'] ?? '') ?? 255,
        filterFKmin: int.tryParse(fpsgo['FILTER_F_KMIN'] ?? '') ?? 0,
        floorBound: int.tryParse(fpsgo['FLOOR_BOUND'] ?? '') ?? 0,
        downThrottle: int.tryParse(fpsgo['DOWN_THROTTLE'] ?? '') ?? 0,
        rescuePercent: int.tryParse(fpsgo['RESCUE_PERCENT'] ?? '') ?? 0,
        rescueEnhanceF: int.tryParse(fpsgo['RESCUE_ENHANCE_F'] ?? '') ?? 0,
        fstbTuneQuantile: int.tryParse(fpsgo['FSTB_TUNE_QUANTILE'] ?? '') ?? 50,
        blcBoost: int.tryParse(fpsgo['BLC_BOOST'] ?? ''),
        bypassNonSf: int.tryParse(fpsgo['BYPASS_NON_SF'] ?? ''),
      ),
      gbe: GbeConfig(
        gbeEnable: int.tryParse(gbe['GBE_ENABLE'] ?? '') ?? 1,
        gbeThrmHdrm: int.tryParse(gbe['GBE_THRM_HDRM'] ?? '') ?? 20,
        magtCurrentAvg: int.tryParse(gbe['MAGT_CURRENT_AVG'] ?? '') ?? 0,
        magtCurrentMax: int.tryParse(gbe['MAGT_CURRENT_MAX'] ?? '') ?? 0,
        magtFpsdropThrs: int.tryParse(gbe['MAGT_FPSDROP_THRS'] ?? '') ?? 0,
      ),
      chargeThermal: ChargeThermalConfig(
        bypassChargeThrottle: bypassCharge,
        hardwareChargeBypass: hwChargeBypass,
        unlockFpsThermal: unlockFps,
        batteryTempLimit:
            (int.tryParse(chargeThermal['BATTERY_TEMP_LIMIT'] ?? '') ?? 48)
                .clamp(35, 60),
        bypassMinBattPct: bypassMinBatt.clamp(0, 95),
        gentleChargeMa:
            int.tryParse(chargeThermal['GENTLE_CHARGE_MA'] ?? '') ?? 0,
        maxChargeMa:
            int.tryParse(chargeThermal['MAX_CHARGE_MA'] ?? '') ?? 0,
        batteryCareEnabled:
            chargeThermal['BATTERY_CARE_ENABLED']?.toLowerCase() == 'true' ||
            chargeThermal['BATTERY_CARE_ENABLED'] == '1',
        batteryCareLimit:
            (int.tryParse(chargeThermal['BATTERY_CARE_LIMIT'] ?? '') ?? 80)
                .clamp(50, 100),
        disableThermalServices:
            chargeThermal['DISABLE_THERMAL_SERVICES']?.toLowerCase() == 'true' ||
            chargeThermal['DISABLE_THERMAL_SERVICES'] == '1',
      ),
      refreshRate: refreshRate,
      touch: TouchConfig(
        gameMode: touchGameMode,
        thpSmooth: touchThpSmooth,
        touchDownThreshold: int.tryParse(
          touch['TOUCH_DOWN_THRESHOLD'] ?? touch['TOUCH_DOWNTHD'] ?? '',
        ) ?? 0,
        touchMoveThreshold: int.tryParse(
          touch['TOUCH_MOVE_THRESHOLD'] ?? touch['TOUCH_MOVETHD'] ?? '',
        ) ?? 0,
        sensorBoost:
            touch['SENSOR_BOOST']?.toLowerCase() == 'true' ||
            touch['SENSOR_BOOST'] == '1',
      ),
      vm: VmConfig(
        swappiness: (int.tryParse(vm['SWAPPINESS'] ?? '') ?? 100).clamp(0, 200),
        statInterval: int.tryParse(vm['STAT_INTERVAL'] ?? '') ?? 5,
        watermarkScaleFactor: int.tryParse(
          vm['WATERMARK_SCALE_FACTOR'] ?? vm['WMARK_SCALE'] ?? '',
        ) ?? 50,
        mglru: vm.containsKey('MGLRU')
            ? (vm['MGLRU']?.toLowerCase() == 'true' || vm['MGLRU'] == '1')
            : (vm.containsKey('MGLRU_ENABLED')
                ? (vm['MGLRU_ENABLED']?.toLowerCase() == 'true' ||
                    vm['MGLRU_ENABLED'] == '1')
                : true),
        mglruMinTtlMs: int.tryParse(vm['MGLRU_MIN_TTL_MS'] ?? '') ?? 0,
        compactionProactiveness:
            int.tryParse(vm['COMPACTION_PROACTIVENESS'] ?? '') ?? 0,
        vfsCachePressure: int.tryParse(vm['VFS_CACHE_PRESSURE'] ?? '') ?? 100,
        schedSchedstats: int.tryParse(vm['SCHED_SCHEDSTATS'] ?? '') ?? 0,
      ),
      extraSections: sections,
      extraSectionKeys: extraSectionKeys,
    );
  }

  /// Serializes a [ProfileConfig] to standard PerfMTK INI format.
  static String serialize(
    ProfileType profile,
    ProfileConfig c, {
    bool gpuFreqInKHz = true,
    String gpuType = 'gpufreqv2',
  }) {
    final title = profileTitle(profile);
    final desc = profileDesc(profile);
    final gpuDvfsSentinel = (gpuType == 'gpufreq') ? 0 : -1;

    final gpuFreqStr = c.gpu.gpuFreq == -1
        ? gpuDvfsSentinel.toString()
        : (gpuFreqInKHz
              ? c.gpu.gpuFreq.toString()
              : (c.gpu.gpuFreq * 1000).toString());

    final gpuGovernorStr = (gpuType == 'gpufreq')
        ? 'none'
        : c.gpu.gpuGovernor;

    final gpuComment = gpuFreqInKHz
        ? '# GPU_FREQ: [265000 - 1400000]=(Fix GPU Frequency), $gpuDvfsSentinel=(re-enable GPU DVFS)'
        : '# GPU_FREQ: [265000000 - 1400000000]=(Fix GPU Frequency), $gpuDvfsSentinel=(re-enable GPU DVFS)';

    final coreStr = c.cpu.coreConfigString.isEmpty ? 'auto' : c.cpu.coreConfigString;
    final maxStr = c.cpu.maxFreqString.isEmpty ? 'auto' : c.cpu.maxFreqString;
    final minStr = c.cpu.minFreqString.isEmpty ? 'auto' : c.cpu.minFreqString;

    final b = StringBuffer()
      ..writeln('# $title Profile Configuration')
      ..writeln('# $desc');
    if (c.configSchemaVersion != null) {
      b.writeln('CONFIG_SCHEMA_VERSION=${c.configSchemaVersion}');
    }
    b
      ..writeln()
      ..writeln('[CPU]')
      ..writeln(
        '# GOVERNOR accepts one value for all policies or one value per CPU policy.',
      )
      ..writeln('GOVERNOR="${c.cpu.governorString}"')
      ..writeln(
        '# *_RATE_LIMIT_US accepts one value for all policies or one value per CPU policy.',
      )
      ..writeln('DOWN_RATE_LIMIT_US="${c.cpu.downRateLimitString}"')
      ..writeln('UP_RATE_LIMIT_US="${c.cpu.upRateLimitString}"')
      ..writeln('CORE_CONFIG="$coreStr"')
      ..writeln('MAX_FREQS="$maxStr"')
      ..writeln('MIN_FREQS="$minStr"');

    void writeExtraKeys(String section, {Set<String> skip = const {}}) {
      final map = c.extraSectionKeys[section];
      if (map == null || map.isEmpty) return;
      for (final kv in map.entries) {
        if (skip.contains(kv.key)) continue;
        final needsQuotes = kv.value.contains(' ') || kv.value.contains('|');
        b.writeln(needsQuotes ? '${kv.key}="${kv.value}"' : '${kv.key}=${kv.value}');
      }
    }

    if (c.cpu.schedEnergyAware != null) {
      b.writeln('SCHED_ENERGY_AWARE=${c.cpu.schedEnergyAware}');
    }
    if (c.cpu.latencySensitive != null) {
      b.writeln('LATENCY_SENSITIVE=${c.cpu.latencySensitive}');
    }
    if (c.cpu.cpuDmaLatencyUs != null) {
      b.writeln('CPU_DMA_LATENCY_US=${c.cpu.cpuDmaLatencyUs}');
    }
    if (c.cpu.taskTurboFeats != null) {
      b.writeln('TASK_TURBO_FEATS=${c.cpu.taskTurboFeats}');
    }
    if (c.cpu.metisPerfMode != null) {
      b.writeln('METIS_PERF_MODE=${c.cpu.metisPerfMode}');
    }
    writeExtraKeys('CPU');

    b
      ..writeln()
      ..writeln('[UCLAMP]')
      ..writeln('UCLAMP_MIN_TOP_APP=${c.uclamp.uclampMinTopApp}')
      ..writeln('UCLAMP_MAX_TOP_APP=${c.uclamp.uclampMaxTopApp}')
      ..writeln('UCLAMP_MIN_FG=${c.uclamp.uclampMinFg}')
      ..writeln('UCLAMP_MAX_FG=${c.uclamp.uclampMaxFg}');

    if (c.uclamp.uclampMinTopAppU1024 != null) {
      b.writeln('UCLAMP_MIN_TOP_APP_U1024=${c.uclamp.uclampMinTopAppU1024}');
    }
    if (c.uclamp.uclampMaxTopAppU1024 != null) {
      b.writeln('UCLAMP_MAX_TOP_APP_U1024=${c.uclamp.uclampMaxTopAppU1024}');
    }
    if (c.uclamp.uclampMinFgU1024 != null) {
      b.writeln('UCLAMP_MIN_FG_U1024=${c.uclamp.uclampMinFgU1024}');
    }
    if (c.uclamp.uclampMaxFgU1024 != null) {
      b.writeln('UCLAMP_MAX_FG_U1024=${c.uclamp.uclampMaxFgU1024}');
    }
    if (c.cpu.latencySensitive != null) {
      b.writeln('LATENCY_SENSITIVE=${c.cpu.latencySensitive}');
    }
    writeExtraKeys('UCLAMP');

    b
      ..writeln()
      ..writeln('[GPU]')
      ..writeln(gpuComment)
      ..writeln('GPU_FREQ=$gpuFreqStr');

    if (gpuType != 'gpufreq' && c.gpu.gpuMinFreq != null && c.gpu.gpuMinFreq! > 0) {
      b.writeln('GPU_MIN_FREQ=${c.gpu.gpuMinFreq}');
    }
    if (gpuType != 'gpufreq' && c.gpu.gpuMaxFreq != null && c.gpu.gpuMaxFreq! > 0) {
      b.writeln('GPU_MAX_FREQ=${c.gpu.gpuMaxFreq}');
    }

    b.writeln('GPU_GOVERNOR="$gpuGovernorStr"');

    if (c.gpu.gedDvfsMargin >= 0) {
      b.writeln('GED_DVFS_MARGIN=${c.gpu.gedDvfsMargin}');
    }
    if (c.gpu.gedLoadingStep >= 0) {
      b.writeln('GED_LOADING_STEP=${c.gpu.gedLoadingStep}');
    }
    if (c.gpu.gedBoostLevel >= 0) {
      b.writeln('GED_BOOST_LEVEL=${c.gpu.gedBoostLevel}');
    }
    if (c.gpu.gedSmartBoost >= 0) {
      b.writeln('GED_SMART_BOOST=${c.gpu.gedSmartBoost}');
    }
    if (c.gpu.gedBoostEnable >= 0) {
      b.writeln('GED_BOOST_ENABLE=${c.gpu.gedBoostEnable}');
    }
    if (c.gpu.gedKpiEnable == 0 || c.gpu.gedKpiEnable == 1) {
      b.writeln('GED_KPI_ENABLE=${c.gpu.gedKpiEnable}');
    }
    writeExtraKeys('GPU');

    b
      ..writeln()
      ..writeln('[DEVFREQ]')
      ..writeln('DVF_GOVERNOR="${c.devfreq.dvfGovernor}"');

    if (c.devfreq.dvfMinFreq > 0) {
      b.writeln('DVF_MIN_FREQ=${c.devfreq.dvfMinFreq}');
    }
    if (c.devfreq.dvfMaxFreq > 0) {
      b.writeln('DVF_MAX_FREQ=${c.devfreq.dvfMaxFreq}');
    }
    writeExtraKeys('DEVFREQ');

    final dvfsrcExtras = c.extraSectionKeys['DVFSRC'];
    if (c.devfreq.dvfsrcTurboQos >= 0 ||
        c.devfreq.forceVcoreOpp != null ||
        (dvfsrcExtras != null && dvfsrcExtras.isNotEmpty)) {
      b
        ..writeln()
        ..writeln('[DVFSRC]');
      if (c.devfreq.dvfsrcTurboQos >= 0) {
        b
          ..writeln('TURBO_QOS=${c.devfreq.dvfsrcTurboQos}')
          ..writeln('REQ_DDR_OPP=${c.devfreq.dvfsrcTurboQos == 1 ? 0 : -1}');
      }
      if (c.devfreq.forceVcoreOpp != null) {
        b.writeln('FORCE_VCORE_OPP=${c.devfreq.forceVcoreOpp}');
      }
      writeExtraKeys('DVFSRC');
    }

    b
      ..writeln()
      ..writeln('[UFS]')
      ..writeln('UFS_GOVERNOR="${c.ufs.ufsGovernor}"')
      ..writeln('UFS_CLK_ENABLE=${c.ufs.ufsClkEnable}');
    if (c.ufs.clkgateDelayMs >= 0) {
      b.writeln('CLKGATE_DELAY_MS=${c.ufs.clkgateDelayMs}');
    }
    if (c.ufs.clkgateEnable >= 0) {
      b.writeln('CLKGATE_ENABLE=${c.ufs.clkgateEnable}');
    }
    if (c.ufs.writeBooster >= 0) {
      b.writeln('WRITE_BOOSTER=${c.ufs.writeBooster}');
    }
    writeExtraKeys('UFS');

    b
      ..writeln()
      ..writeln('[FPSGO]')
      ..writeln('# FORCE_ONOFF: 0=off, 1=on, 2=free(default)')
      ..writeln('FORCE_ONOFF=${c.fpsgo.forceOnOff}')
      ..writeln('BOOST_TA=${c.fpsgo.boostTa}');

    if (c.fpsgo.fstbTuneQuantile > 0) {
      b.writeln('FSTB_TUNE_QUANTILE=${c.fpsgo.fstbTuneQuantile}');
    }
    final blcBoost =
        c.fpsgo.blcBoost ?? (c.fpsgo.fstbTuneQuantile >= 95 ? 1 : null);
    if (blcBoost != null) {
      b.writeln('BLC_BOOST=$blcBoost');
    }
    final bypassNonSf =
        c.fpsgo.bypassNonSf ?? (c.fpsgo.fstbTuneQuantile >= 95 ? 1 : null);
    if (bypassNonSf != null) {
      b.writeln('BYPASS_NON_SF=$bypassNonSf');
    }

    if (c.fpsgo.fbtBhrOpp > 0) {
      b.writeln('FBT_BHR_OPP=${c.fpsgo.fbtBhrOpp}');
    }
    b
      ..writeln('RESCUE_ENABLE=${c.fpsgo.rescueEnable}')
      ..writeln('ULTRA_RESCUE=${c.fpsgo.ultraRescue}');
    if (c.fpsgo.cpumaskHeavy != 255) {
      b.writeln('CPUMASK_HEAVY=${c.fpsgo.cpumaskHeavy}');
    }
    if (c.fpsgo.filterFKmin > 0) {
      b.writeln('FILTER_F_KMIN=${c.fpsgo.filterFKmin}');
    }
    if (c.fpsgo.floorBound > 0) {
      b.writeln('FLOOR_BOUND=${c.fpsgo.floorBound}');
    }
    if (c.fpsgo.downThrottle != 0) {
      b.writeln('DOWN_THROTTLE=${c.fpsgo.downThrottle}');
    }
    if (c.fpsgo.rescuePercent > 0) {
      b.writeln('RESCUE_PERCENT=${c.fpsgo.rescuePercent}');
    }
    if (c.fpsgo.rescueEnhanceF > 0) {
      b.writeln('RESCUE_ENHANCE_F=${c.fpsgo.rescueEnhanceF}');
    }
    writeExtraKeys('FPSGO');

    b
      ..writeln()
      ..writeln('[GBE]')
      ..writeln('GBE_ENABLE=${c.gbe.gbeEnable}')
      ..writeln('GBE_THRM_HDRM=${c.gbe.gbeThrmHdrm}');

    if (c.gbe.magtCurrentAvg > 0) {
      b.writeln('MAGT_CURRENT_AVG=${c.gbe.magtCurrentAvg}');
    }
    if (c.gbe.magtCurrentMax > 0) {
      b.writeln('MAGT_CURRENT_MAX=${c.gbe.magtCurrentMax}');
    }
    if (c.gbe.magtFpsdropThrs > 0 || c.gbe.magtCurrentAvg > 0) {
      b.writeln('MAGT_FPSDROP_THRS=${c.gbe.magtFpsdropThrs}');
    }
    writeExtraKeys('GBE');

    b
      ..writeln()
      ..writeln('[THERMAL_CHARGE]')
      ..writeln('BYPASS_CHARGE_THROTTLE=${c.chargeThermal.bypassChargeThrottle}')
      ..writeln('HARDWARE_CHARGE_BYPASS=${c.chargeThermal.hardwareChargeBypass}');

    if (c.chargeThermal.gentleChargeMa > 0) {
      b.writeln('GENTLE_CHARGE_MA=${c.chargeThermal.gentleChargeMa}');
    }
    if (c.chargeThermal.maxChargeMa > 0) {
      b.writeln('MAX_CHARGE_MA=${c.chargeThermal.maxChargeMa}');
    }

    b
      ..writeln('UNLOCK_FPS_THERMAL=${c.chargeThermal.unlockFpsThermal}')
      ..writeln('BATTERY_TEMP_LIMIT=${c.chargeThermal.batteryTempLimit}')
      ..writeln('BYPASS_MIN_BATT_PCT=${c.chargeThermal.bypassMinBattPct}');

    if (c.chargeThermal.batteryCareEnabled) {
      b.writeln('BATTERY_CARE_ENABLED=${c.chargeThermal.batteryCareEnabled}');
      b.writeln('BATTERY_CARE_LIMIT=${c.chargeThermal.batteryCareLimit}');
    }
    if (c.chargeThermal.disableThermalServices) {
      b.writeln('DISABLE_THERMAL_SERVICES=${c.chargeThermal.disableThermalServices}');
    }
    writeExtraKeys('THERMAL_CHARGE');

    b
      ..writeln()
      ..writeln('[DISPLAY]')
      ..writeln('REFRESH_RATE=${c.refreshRate}');
    writeExtraKeys('DISPLAY');

    b
      ..writeln()
      ..writeln('[VM]')
      ..writeln('SWAPPINESS=${c.vm.swappiness}')
      ..writeln('STAT_INTERVAL=${c.vm.statInterval}')
      ..writeln('WATERMARK_SCALE_FACTOR=${c.vm.watermarkScaleFactor}')
      ..writeln('MGLRU=${c.vm.mglru}');

    if (c.vm.mglruMinTtlMs >= 0) {
      b.writeln('MGLRU_MIN_TTL_MS=${c.vm.mglruMinTtlMs}');
    }
    b.writeln('COMPACTION_PROACTIVENESS=${c.vm.compactionProactiveness}');
    if (c.vm.vfsCachePressure > 0) {
      b.writeln('VFS_CACHE_PRESSURE=${c.vm.vfsCachePressure}');
    }
    if (c.vm.schedSchedstats > 0) {
      b.writeln('SCHED_SCHEDSTATS=${c.vm.schedSchedstats}');
    }
    writeExtraKeys('VM');

    b
      ..writeln()
      ..writeln('[TOUCH]')
      ..writeln('GAME_MODE=${c.touch.gameMode}')
      ..writeln('THP_SMOOTH=${c.touch.thpSmooth}')
      ..writeln('TOUCH_DOWN_THRESHOLD=${c.touch.touchDownThreshold}')
      ..writeln('TOUCH_MOVE_THRESHOLD=${c.touch.touchMoveThreshold}')
      ..writeln('SENSOR_BOOST=${c.touch.sensorBoost}');
    writeExtraKeys('TOUCH');

    for (final entry in c.extraSections.entries) {
      b
        ..writeln()
        ..writeln('[${entry.key}]');
      for (final kv in entry.value.entries) {
        b.writeln('${kv.key}=${kv.value}');
      }
    }

    return b.toString();
  }

  static String profileTitle(ProfileType p) {
    switch (p) {
      case ProfileType.performance:
        return 'PERFORMANCE';
      case ProfileType.balanced:
        return 'BALANCED';
      case ProfileType.powersave:
        return 'POWERSAVE';
      case ProfileType.powersavePlus:
        return 'POWERSAVE+';
    }
  }

  static String profileDesc(ProfileType p) {
    switch (p) {
      case ProfileType.performance:
        return 'Maximizes performance, higher power consumption';
      case ProfileType.balanced:
        return 'Balance between performance and battery life';
      case ProfileType.powersave:
        return 'Optimizes battery life, reduced performance';
      case ProfileType.powersavePlus:
        return 'Maximum battery saving, minimal performance';
    }
  }

  static List<int> parseIntList(String? s) {
    if (s == null || s.isEmpty || s.trim() == 'auto') return [];
    return s
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty && e.trim() != 'auto')
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toList();
  }

  static List<int> parseNonNegativeIntList(String? s) {
    if (s == null || s.isEmpty || s.trim() == 'auto') return [];
    final out = <int>[];
    for (final token in s.trim().split(RegExp(r'\s+'))) {
      if (token.isEmpty || token == 'auto') continue;
      final val = int.tryParse(token);
      if (val != null && val >= 0) {
        out.add(val);
      }
    }
    return out;
  }

  static List<String> parseStrList(String? s) {
    if (s == null || s.isEmpty) return [];
    return s.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  }

  static int _parseGedKpi(String? raw) {
    final parsed = int.tryParse(raw?.trim() ?? '');
    return (parsed == 0 || parsed == 1) ? parsed! : -1;
  }
}
