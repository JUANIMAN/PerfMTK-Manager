import 'dart:math' as math;

/// Represents a single CPU frequency policy (cluster).
class CpuPolicy {
  final int index;
  final String path;

  /// Optional cluster name reported by `perfmtk --caps` (e.g. "Big Cluster").
  final String? name;

  /// Core numbers belonging to this cluster (e.g. [0, 1, 2, 3]).
  final List<int> cpus;

  /// Available frequencies in KHz, sorted descending.
  final List<int> freqs;

  /// Available governor names.
  final List<String> governors;

  /// Maximum frequency in KHz (hardware cap).
  final int maxFreq;

  /// Minimum frequency in KHz (hardware floor).
  final int minFreq;

  const CpuPolicy({
    required this.index,
    required this.path,
    this.name,
    required this.cpus,
    required this.freqs,
    required this.governors,
    required this.maxFreq,
    required this.minFreq,
  });

  /// Human-readable cluster name.
  String get clusterName {
    final provided = name?.trim();
    if (provided != null && provided.isNotEmpty) return provided;
    switch (index) {
      case 0:
        return 'Little Cluster';
      case 1:
        return 'Mid Cluster';
      case 2:
        return 'Prime Cluster';
      default:
        return 'Cluster $index';
    }
  }

  /// Short CPU range label, e.g. "cpu0-3" or "cpu7".
  String get cpuLabel {
    if (cpus.isEmpty) return '';
    if (cpus.length == 1) return 'cpu${cpus.first}';
    return 'cpu${cpus.first}-${cpus.last}';
  }
}

/// Full hardware description parsed from
/// `/data/adb/modules/perfmtk/config/device.conf`.
class DeviceConfig {
  final String socName;
  final String archType;
  final String gpuType;
  final int totalPolicies;

  /// CPU frequency policies (one per cluster).
  final List<CpuPolicy> policies;

  /// GPU available frequencies in **KHz**, sorted descending.
  /// Extracted from GPU_OPP_TABLE (new) or GPU_FREQS converted (legacy).
  final List<int> gpuFreqs;
  final List<String> gpuGovernors;

  /// True when device.conf uses GPU_OPP_TABLE (KHz unit for GPU_FREQ in
  /// profile configs). False when it uses legacy GPU_FREQS (Hz unit).
  final bool gpuFreqInKHz;

  /// DRAM DVFS available frequencies in Hz, sorted ascending.
  final List<int> dvfFreqs;
  final List<String> dvfGovernors;
  final bool dvfAvailable;

  /// UFS available frequencies in Hz.
  final List<int> ufsFreqs;
  final List<String> ufsGovernors;
  final bool ufsAvailable;

  /// Hardware feature capabilities detected by daemon/CLI
  final bool hasEas;
  final bool hasUclamp;
  final bool hasGbe;
  final bool hasFpsgo;
  final bool hasChargeBypass;
  final bool hasHardwareBypass;
  final bool hasChargeSuspend;
  final bool hasSmartFastCharge;
  final bool hasBatteryCare;
  final bool hasDvfsrcHelper;
  final bool hasNetworkFqCodel;
  final bool hasLmkdDynamic;
  final bool hasPowerhook;
  final bool hasThermalhook;
  final bool hasTaskTurbo;
  final bool hasSchedCtl;
  final bool hasAdaptiveBudget;
  final bool hasGedKpi;
  final bool hasGameDownscale;
  final int totalRamMb;

  /// Maximum detected display refresh rate (e.g. 60, 90, 120, 144).
  final int maxDisplayFps;

  /// Dynamic DRAM bounds in Hz.
  final int minDramFreq;
  final int maxDramFreq;

  /// Dynamic GPU bounds in KHz.
  final int minGpuFreqKhz;
  final int maxGpuFreqKhz;

  const DeviceConfig({
    required this.socName,
    required this.archType,
    required this.gpuType,
    required this.totalPolicies,
    required this.policies,
    required this.gpuFreqs,
    required this.gpuGovernors,
    this.gpuFreqInKHz = true,
    required this.dvfFreqs,
    required this.dvfGovernors,
    this.dvfAvailable = true,
    required this.ufsFreqs,
    required this.ufsGovernors,
    this.ufsAvailable = true,
    this.hasEas = true,
    this.hasUclamp = true,
    this.hasGbe = false,
    this.hasFpsgo = false,
    this.hasChargeBypass = false,
    this.hasHardwareBypass = false,
    this.hasChargeSuspend = false,
    this.hasSmartFastCharge = false,
    this.hasBatteryCare = false,
    this.hasDvfsrcHelper = false,
    this.hasNetworkFqCodel = false,
    this.hasLmkdDynamic = false,
    this.hasPowerhook = false,
    this.hasThermalhook = false,
    this.hasTaskTurbo = false,
    this.hasSchedCtl = false,
    this.hasAdaptiveBudget = false,
    this.hasGedKpi = false,
    this.hasGameDownscale = false,
    this.totalRamMb = 0,
    this.maxDisplayFps = 120,
    this.minDramFreq = 0,
    this.maxDramFreq = 0,
    this.minGpuFreqKhz = 0,
    this.maxGpuFreqKhz = 0,
  });

  /// Creates a [DeviceConfig] directly from the JSON returned by
  /// `perfmtk --caps --json` (CAPABILITIES_JSON endpoint).
  factory DeviceConfig.fromJson(Map<String, dynamic> json) {
    final soc = _asMap(json['soc']);
    final features = _asMap(json['features']);
    final gpu = _asMap(json['gpu']);
    final dram = _asMap(json['dram']);
    final ufs = _asMap(json['ufs']);
    final display = _asMap(json['display']);
    final rawPolicies = json['cpu_policies'];
    final policiesList = rawPolicies is List ? rawPolicies : const [];

    final policies = <CpuPolicy>[];
    for (var i = 0; i < policiesList.length; i++) {
      final rawPolicy = policiesList[i];
      if (rawPolicy is! Map<String, dynamic>) continue;
      final cpus = _asIntList(rawPolicy['cpus']);
      final freqs = _asIntList(rawPolicy['available_freqs']);
      final govs = _asStringList(rawPolicy['available_governors']);
      final rawName = rawPolicy['cluster_name'];
      final clusterName =
          rawName is String && rawName.trim().isNotEmpty
              ? rawName.trim()
              : null;
      policies.add(
        CpuPolicy(
          index: _asInt(rawPolicy['id'], i),
          path: _asString(rawPolicy['path'], ''),
          name: clusterName,
          cpus: cpus,
          freqs: freqs,
          governors: govs,
          maxFreq: _asInt(
            rawPolicy['max_freq'],
            freqs.isNotEmpty ? freqs.first : 0,
          ),
          minFreq: _asInt(
            rawPolicy['min_freq'],
            freqs.isNotEmpty ? freqs.last : 0,
          ),
        ),
      );
    }

    final gpuFreqs = _asIntList(gpu['available_freqs']);
    final gpuGovs = _asStringList(gpu['available_governors']);

    final dramFreqs = _asIntList(dram['available_freqs']);
    final dramGovs = _asStringList(dram['available_governors']);

    final ufsFreqs = _asIntList(ufs['available_freqs']);
    final ufsGovs = _asStringList(ufs['available_governors']);

    final positiveDramFreqs = dramFreqs.where((f) => f > 0);
    final positiveGpuFreqs = gpuFreqs.where((f) => f > 0);
    final resolvedMinDram = _asInt(dram['min_freq'], 0);
    final resolvedMaxDram = _asInt(dram['max_freq'], 0);
    final resolvedMinGpu = _asInt(gpu['min_freq_khz'], 0);
    final resolvedMaxGpu = _asInt(gpu['max_freq_khz'], 0);

    final hasChargeBypassFlag = _asBool(features['charge_bypass'], false);
    final hasChargeSuspendFlag = _asBool(features['charge_suspend'], false);
    final hasSmartFastChargeRaw = features['smart_fast_charge'];
    final hasSmartFastChargeOrFalse =
        hasSmartFastChargeRaw is bool ? hasSmartFastChargeRaw : false;

    return DeviceConfig(
      socName: _asString(soc['name'], 'Unknown'),
      archType: _asString(soc['arch'], 'Unknown'),
      gpuType: _asString(gpu['type'], _asString(soc['gpu_type'], 'Unknown')),
      totalPolicies: _asInt(json['total_policies'], policies.length),
      policies: policies,
      gpuFreqs: gpuFreqs,
      gpuGovernors: gpuGovs,
      gpuFreqInKHz: true,
      dvfFreqs: dramFreqs,
      dvfGovernors: dramGovs,
      dvfAvailable: _asBool(
        dram['available'],
        _asBool(features['dram_dvfs'], true),
      ),
      ufsFreqs: ufsFreqs,
      ufsGovernors: ufsGovs,
      ufsAvailable: _asBool(
        ufs['available'],
        _asBool(features['ufs'], true),
      ),
      hasEas: _asBool(features['eas'], true),
      hasUclamp: _asBool(features['uclamp'], true),
      hasGbe: _asBool(features['gbe'], false),
      hasFpsgo: _asBool(features['fpsgo'], false),
      hasChargeBypass:
          hasChargeBypassFlag ||
          hasSmartFastChargeOrFalse ||
          hasChargeSuspendFlag,
      hasHardwareBypass: hasChargeBypassFlag,
      hasChargeSuspend: hasChargeSuspendFlag,
      hasSmartFastCharge: _asBool(features['smart_fast_charge'], true),
      hasBatteryCare: _asBool(features['battery_care'], false),
      hasDvfsrcHelper: _asBool(features['dvfsrc_helper'], false),
      hasNetworkFqCodel: _asBool(features['network_fq_codel'], false),
      hasLmkdDynamic: _asBool(features['lmkd_dynamic'], false),
      hasPowerhook: _asBool(features['powerhook'], false),
      hasThermalhook: _asBool(features['thermalhook'], false),
      hasTaskTurbo: _asBool(features['task_turbo'], false),
      hasSchedCtl: _asBool(features['sched_ctl'], false),
      hasAdaptiveBudget: _asBool(features['adaptive_budget'], false),
      hasGedKpi: _asBool(features['ged_kpi'], false),
      hasGameDownscale: _asBool(features['game_downscale'], false),
      totalRamMb: _asInt(soc['total_ram_mb'], 0),
      maxDisplayFps:
          _asNullableInt(display['max_fps']) ??
          _asNullableInt(display['max_display_fps']) ??
          _asNullableInt(soc['max_display_fps']) ??
          _asNullableInt(features['max_display_fps']) ??
          _asNullableInt(json['max_display_fps']) ??
          120,
      minDramFreq: resolvedMinDram > 0
          ? resolvedMinDram
          : (positiveDramFreqs.isNotEmpty
              ? positiveDramFreqs.reduce(math.min)
              : 0),
      maxDramFreq: resolvedMaxDram > 0
          ? resolvedMaxDram
          : (positiveDramFreqs.isNotEmpty
              ? positiveDramFreqs.reduce(math.max)
              : 0),
      minGpuFreqKhz: resolvedMinGpu > 0
          ? resolvedMinGpu
          : (positiveGpuFreqs.isNotEmpty
              ? positiveGpuFreqs.reduce(math.min)
              : 0),
      maxGpuFreqKhz: resolvedMaxGpu > 0
          ? resolvedMaxGpu
          : (positiveGpuFreqs.isNotEmpty
              ? positiveGpuFreqs.reduce(math.max)
              : 0),
    );
  }

  /// Fallback config used when device.conf cannot be read.
  factory DeviceConfig.empty() {
    return const DeviceConfig(
      socName: 'Unknown',
      archType: 'Unknown',
      gpuType: 'Unknown',
      totalPolicies: 0,
      policies: [],
      gpuFreqs: [],
      gpuGovernors: [
        'userspace',
        'performance',
        'powersave',
        'simple_ondemand',
      ],
      gpuFreqInKHz: true,
      dvfFreqs: [],
      dvfGovernors: [
        'userspace',
        'performance',
        'powersave',
        'simple_ondemand',
      ],
      dvfAvailable: true,
      ufsFreqs: [],
      ufsGovernors: [
        'simple_ondemand',
        'userspace',
        'performance',
        'powersave',
      ],
      ufsAvailable: true,
      hasEas: true,
      hasUclamp: true,
      hasGbe: false,
      hasFpsgo: false,
      hasChargeBypass: false,
      hasHardwareBypass: false,
      hasSmartFastCharge: false,
      hasBatteryCare: false,
      hasNetworkFqCodel: false,
      hasLmkdDynamic: false,
      hasPowerhook: false,
      hasThermalhook: false,
      hasTaskTurbo: false,
      hasSchedCtl: false,
      hasAdaptiveBudget: false,
      hasGedKpi: false,
      hasGameDownscale: false,
      maxDisplayFps: 120,
      minDramFreq: 0,
      maxDramFreq: 0,
      minGpuFreqKhz: 0,
      maxGpuFreqKhz: 0,
    );
  }

  // ── Computed helpers ───────────────────────────────────────────────────────

  /// The GPU_FREQ value that means "re-enable DVFS" in profile .conf files.
  ///   • gpufreqv2 / devfreq driver → **-1**
  ///   • legacy gpufreq driver → **0**
  int get gpuDvfsSentinel => (gpuType == 'gpufreq') ? 0 : -1;

  /// True when this device exposes a configurable GPU governor.
  /// Legacy gpufreq devices write `GPU_GOVERNOR="none"`.
  bool get gpuHasGovernor => gpuGovernors.isNotEmpty &&
      !(gpuGovernors.length == 1 && gpuGovernors.first == 'none');

  /// True when the GPU driver supports dynamic DVFS min/max frequency clamping
  /// (gpufreqv2 / devfreq). False on legacy gpufreq which does not have min/max tuneables.
  bool get gpuSupportsMinMaxFreq => gpuType != 'gpufreq' && gpuType != 'none';
}

Map<String, dynamic> _asMap(Object? v) =>
    v is Map<String, dynamic> ? v : const {};

String _asString(Object? v, String fallback) => v is String ? v : fallback;

int _asInt(Object? v, int fallback) =>
    v is int ? v : (v is num ? v.toInt() : fallback);

int? _asNullableInt(Object? v) =>
    v is int ? v : (v is num ? v.toInt() : null);

bool _asBool(Object? v, bool fallback) => v is bool ? v : fallback;

List<int> _asIntList(Object? v) => v is List
    ? [
        for (final item in v)
          if (item is num) item.toInt(),
      ]
    : <int>[];

List<String> _asStringList(Object? v) => v is List
    ? [
        for (final item in v)
          if (item != null) item.toString(),
      ]
    : <String>[];

