/// Live snapshot returned by the daemon `DIAG_JSON` IPC / `perfmtk --diag-json`.
class EngineDiagnostics {
  final String version;
  final int uptimeMs;
  final EngineFsmDiag fsm;
  final EngineIoDiag io;
  final EngineQueueDiag eventQueue;
  final EngineAsyncWorkerDiag asyncWorker;
  final EngineFastPathDiag fastPath;
  final EnginePowerHookDiag powerhook;
  final EngineThermalHookDiag thermalhook;
  final EngineMcupmDiag mcupm;
  final List<EngineDriverDiag> drivers;
  final Map<String, dynamic> _rawJson;

  const EngineDiagnostics({
    required this.version,
    required this.uptimeMs,
    required this.fsm,
    required this.io,
    required this.eventQueue,
    required this.asyncWorker,
    this.fastPath = const EngineFastPathDiag(),
    required this.powerhook,
    this.thermalhook = const EngineThermalHookDiag(),
    this.mcupm = const EngineMcupmDiag(),
    required this.drivers,
    Map<String, dynamic> rawJson = const {},
  }) : _rawJson = rawJson;

  factory EngineDiagnostics.fromJson(Map<String, dynamic> json) {
    final fsmMap = _asMap(json['fsm']);
    final ioMap = _asMap(json['io']);
    final eqMap = _asMap(json['event_queue']);
    final awMap = _asMap(json['async_worker']);
    final fpMap = _asMap(json['fast_path']);
    final phMap = _asMap(json['powerhook']);
    final thMap = _asMap(json['thermalhook']);
    final mcMap = _asMap(json['mcupm']);
    final rawDrivers = json['drivers'];
    final drivers = <EngineDriverDiag>[
      if (rawDrivers is List)
        for (final item in rawDrivers)
          if (item is Map<String, dynamic>) EngineDriverDiag.fromJson(item),
    ];

    return EngineDiagnostics(
      version: _asString(json['version'], ''),
      uptimeMs: _asInt(json['uptime_ms'], 0),
      fsm: EngineFsmDiag.fromJson(fsmMap),
      io: EngineIoDiag.fromJson(ioMap),
      eventQueue: EngineQueueDiag.fromJson(eqMap),
      asyncWorker: EngineAsyncWorkerDiag.fromJson(awMap),
      fastPath: EngineFastPathDiag.fromJson(fpMap),
      powerhook: EnginePowerHookDiag.fromJson(phMap),
      thermalhook: EngineThermalHookDiag.fromJson(thMap),
      mcupm: EngineMcupmDiag.fromJson(mcMap),
      drivers: drivers,
      rawJson: json,
    );
  }

  /// Returns a deep-enough copy of the diagnostic JSON with user-identifying
  /// foreground package names redacted so reports are safe to share.
  Map<String, dynamic> toSanitizedJson() {
    final copy = _cloneMap(_rawJson.isNotEmpty
        ? _rawJson
        : <String, dynamic>{
            'version': version,
            'uptime_ms': uptimeMs,
            'fsm': fsm.toJson(),
            'io': io.toJson(),
            'event_queue': eventQueue.toJson(),
            'async_worker': asyncWorker.toJson(),
            'fast_path': fastPath.toJson(),
            'powerhook': powerhook.toJson(),
            'thermalhook': thermalhook.toJson(),
            'mcupm': mcupm.toJson(),
            'drivers': drivers.map((d) => d.toJson()).toList(),
          });

    final fsmSection = copy['fsm'];
    if (fsmSection is Map<String, dynamic>) {
      final cur = fsmSection['current_app']?.toString() ?? '';
      if (cur.isNotEmpty && cur != 'none') {
        fsmSection['current_app'] = '<redacted>';
      }
      final pend = fsmSection['pending_app']?.toString() ?? '';
      if (pend.isNotEmpty && pend != 'none') {
        fsmSection['pending_app'] = '<redacted>';
      }
    }
    return copy;
  }

  static Map<String, dynamic> _cloneMap(Map<String, dynamic> src) {
    final out = <String, dynamic>{};
    for (final e in src.entries) {
      final v = e.value;
      if (v is Map<String, dynamic>) {
        out[e.key] = _cloneMap(v);
      } else if (v is List) {
        out[e.key] = [
          for (final item in v)
            item is Map<String, dynamic> ? _cloneMap(item) : item,
        ];
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }
}

class EngineFsmDiag {
  final String display;
  final String policy;
  final String fgState;
  final String thermal;
  final int transitionSeq;
  final String activeProfile;
  final String defaultProfile;
  final String screenOffProfile;
  final String currentApp;
  final int fgPid;
  final String pendingApp;
  final int debounceMs;
  final double socTempC;
  final double battTempC;
  final bool charging;
  final bool usbPresent;
  final bool hasAppRule;

  const EngineFsmDiag({
    this.display = 'UNKNOWN',
    this.policy = 'UNKNOWN',
    this.fgState = 'UNKNOWN',
    this.thermal = 'UNKNOWN',
    this.transitionSeq = 0,
    this.activeProfile = 'balanced',
    this.defaultProfile = 'balanced',
    this.screenOffProfile = 'powersave+',
    this.currentApp = 'none',
    this.fgPid = 0,
    this.pendingApp = '',
    this.debounceMs = 0,
    this.socTempC = 0.0,
    this.battTempC = 0.0,
    this.charging = false,
    this.usbPresent = false,
    this.hasAppRule = false,
  });

  factory EngineFsmDiag.fromJson(Map<String, dynamic> json) => EngineFsmDiag(
    display: _asString(json['display'], 'UNKNOWN'),
    policy: _asString(json['policy'], 'UNKNOWN'),
    fgState: _asString(json['fg_state'], 'UNKNOWN'),
    thermal: _asString(json['thermal'], 'UNKNOWN'),
    transitionSeq: _asInt(json['transition_seq'], 0),
    activeProfile: _asString(json['active_profile'], 'balanced'),
    defaultProfile: _asString(json['default_profile'], 'balanced'),
    screenOffProfile: _asString(json['screen_off_profile'], 'powersave+'),
    currentApp: _asString(json['current_app'], 'none'),
    fgPid: _asInt(json['fg_pid'], 0),
    pendingApp: _asString(json['pending_app'], ''),
    debounceMs: _asInt(json['debounce_ms'], 0),
    socTempC: _asDouble(json['soc_temp_c'], 0.0),
    battTempC: _asDouble(json['batt_temp_c'], 0.0),
    charging: _asBool(json['charging'], false),
    usbPresent: _asBool(json['usb_present'], false),
    hasAppRule: _asBool(json['has_app_rule'], false),
  );

  Map<String, dynamic> toJson() => {
    'display': display,
    'policy': policy,
    'fg_state': fgState,
    'thermal': thermal,
    'transition_seq': transitionSeq,
    'active_profile': activeProfile,
    'default_profile': defaultProfile,
    'screen_off_profile': screenOffProfile,
    'current_app': currentApp,
    'fg_pid': fgPid,
    'pending_app': pendingApp,
    'debounce_ms': debounceMs,
    'soc_temp_c': socTempC,
    'batt_temp_c': battTempC,
    'charging': charging,
    'usb_present': usbPresent,
    'has_app_rule': hasAppRule,
  };
}

class EngineIoError {
  final String path;
  final int errno;
  final String op;
  final int count;
  final int lastMs;

  const EngineIoError({
    required this.path,
    required this.errno,
    required this.op,
    required this.count,
    required this.lastMs,
  });

  factory EngineIoError.fromJson(Map<String, dynamic> json) => EngineIoError(
    path: _asString(json['path'], ''),
    errno: _asInt(json['errno'], 0),
    op: _asString(json['op'], 'write'),
    count: _asInt(json['count'], 1),
    lastMs: _asInt(json['last_ms'], 0),
  );

  Map<String, dynamic> toJson() => {
    'path': path,
    'errno': errno,
    'op': op,
    'count': count,
    'last_ms': lastMs,
  };
}

class EngineIoDiag {
  final int writeOk;
  final int writeErr;
  final int readOk;
  final int readErr;
  final int lastErrno;
  final String lastErrPath;
  final List<EngineIoError> recentErrors;

  const EngineIoDiag({
    this.writeOk = 0,
    this.writeErr = 0,
    this.readOk = 0,
    this.readErr = 0,
    this.lastErrno = 0,
    this.lastErrPath = '',
    this.recentErrors = const [],
  });

  factory EngineIoDiag.fromJson(Map<String, dynamic> json) {
    final rawErrs = json['recent_errors'];
    final errs = <EngineIoError>[
      if (rawErrs is List)
        for (final item in rawErrs)
          if (item is Map<String, dynamic>) EngineIoError.fromJson(item),
    ];
    return EngineIoDiag(
      writeOk: _asInt(json['write_ok'], 0),
      writeErr: _asInt(json['write_err'], 0),
      readOk: _asInt(json['read_ok'], 0),
      readErr: _asInt(json['read_err'], 0),
      lastErrno: _asInt(json['last_errno'], 0),
      lastErrPath: _asString(json['last_err_path'], ''),
      recentErrors: errs,
    );
  }

  Map<String, dynamic> toJson() => {
    'write_ok': writeOk,
    'write_err': writeErr,
    'read_ok': readOk,
    'read_err': readErr,
    'last_errno': lastErrno,
    'last_err_path': lastErrPath,
    'recent_errors': recentErrors.map((e) => e.toJson()).toList(),
  };
}

class EngineQueueDiag {
  final int pending;
  final int capacity;
  final int pushed;
  final int dropped;

  const EngineQueueDiag({
    this.pending = 0,
    this.capacity = 32,
    this.pushed = 0,
    this.dropped = 0,
  });

  factory EngineQueueDiag.fromJson(Map<String, dynamic> json) => EngineQueueDiag(
    pending: _asInt(json['pending'], 0),
    capacity: _asInt(json['capacity'], 32),
    pushed: _asInt(json['pushed'], 0),
    dropped: _asInt(json['dropped'], 0),
  );

  Map<String, dynamic> toJson() => {
    'pending': pending,
    'capacity': capacity,
    'pushed': pushed,
    'dropped': dropped,
  };
}

class EngineAsyncWorkerDiag {
  final int jobsProfile;
  final int jobsSafety;
  final int jobsThermal;
  final int jobsCompaction;
  final int lastProfileMs;
  final int maxProfileMs;
  final String slowestDriver;
  final int slowestDriverMs;

  const EngineAsyncWorkerDiag({
    this.jobsProfile = 0,
    this.jobsSafety = 0,
    this.jobsThermal = 0,
    this.jobsCompaction = 0,
    this.lastProfileMs = 0,
    this.maxProfileMs = 0,
    this.slowestDriver = '',
    this.slowestDriverMs = 0,
  });

  factory EngineAsyncWorkerDiag.fromJson(Map<String, dynamic> json) =>
      EngineAsyncWorkerDiag(
        jobsProfile: _asInt(json['jobs_profile'], 0),
        jobsSafety: _asInt(json['jobs_safety'], 0),
        jobsThermal: _asInt(json['jobs_thermal'], 0),
        jobsCompaction: _asInt(json['jobs_compaction'], 0),
        lastProfileMs: _asInt(json['last_profile_ms'], 0),
        maxProfileMs: _asInt(json['max_profile_ms'], 0),
        slowestDriver: _asString(json['slowest_driver'], ''),
        slowestDriverMs: _asInt(json['slowest_driver_ms'], 0),
      );

  Map<String, dynamic> toJson() => {
    'jobs_profile': jobsProfile,
    'jobs_safety': jobsSafety,
    'jobs_thermal': jobsThermal,
    'jobs_compaction': jobsCompaction,
    'last_profile_ms': lastProfileMs,
    'max_profile_ms': maxProfileMs,
    'slowest_driver': slowestDriver,
    'slowest_driver_ms': slowestDriverMs,
  };
}

class EngineFastPathDiag {
  final int lastMs;
  final int maxMs;
  final String slowestDriver;
  final int slowestDriverMs;

  const EngineFastPathDiag({
    this.lastMs = 0,
    this.maxMs = 0,
    this.slowestDriver = '',
    this.slowestDriverMs = 0,
  });

  factory EngineFastPathDiag.fromJson(Map<String, dynamic> json) =>
      EngineFastPathDiag(
        lastMs: _asInt(json['last_ms'], 0),
        maxMs: _asInt(json['max_ms'], 0),
        slowestDriver: _asString(json['slowest_driver'], ''),
        slowestDriverMs: _asInt(json['slowest_driver_ms'], 0),
      );

  Map<String, dynamic> toJson() => {
    'last_ms': lastMs,
    'max_ms': maxMs,
    'slowest_driver': slowestDriver,
    'slowest_driver_ms': slowestDriverMs,
  };
}

class EnginePowerHookDiag {
  final bool wrapped;
  final bool active;
  final int abiVersion;
  final int halPid;
  final int flags;

  const EnginePowerHookDiag({
    this.wrapped = false,
    this.active = false,
    this.abiVersion = 0,
    this.halPid = -1,
    this.flags = 0,
  });

  factory EnginePowerHookDiag.fromJson(Map<String, dynamic> json) =>
      EnginePowerHookDiag(
        wrapped: _asBool(json['wrapped'], false),
        active: _asBool(json['active'], false),
        abiVersion: _asInt(json['abi_version'], 0),
        halPid: _asInt(json['hal_pid'], -1),
        flags: _asInt(json['flags'], 0),
      );

  Map<String, dynamic> toJson() => {
    'wrapped': wrapped,
    'active': active,
    'abi_version': abiVersion,
    'hal_pid': halPid,
    'flags': flags,
  };
}

class EngineThermalHookDiag {
  final bool wrapped;
  final bool active;
  final int halPid;
  final int guard;

  const EngineThermalHookDiag({
    this.wrapped = false,
    this.active = false,
    this.halPid = -1,
    this.guard = 0,
  });

  factory EngineThermalHookDiag.fromJson(Map<String, dynamic> json) =>
      EngineThermalHookDiag(
        wrapped: _asBool(json['wrapped'], false),
        active: _asBool(json['active'], false),
        halPid: _asInt(json['hal_pid'], -1),
        guard: _asInt(json['guard'], 0),
      );

  Map<String, dynamic> toJson() => {
    'wrapped': wrapped,
    'active': active,
    'hal_pid': halPid,
    'guard': guard,
  };
}

class EngineMcupmDiag {
  final int cpuLimit;
  final int gpuLimit;
  final String cpuCeilings;

  const EngineMcupmDiag({
    this.cpuLimit = 0,
    this.gpuLimit = 0,
    this.cpuCeilings = '',
  });

  factory EngineMcupmDiag.fromJson(Map<String, dynamic> json) =>
      EngineMcupmDiag(
        cpuLimit: _asInt(json['cpu_limit'], 0),
        gpuLimit: _asInt(json['gpu_limit'], 0),
        cpuCeilings: _asString(json['cpu_ceilings'], ''),
      );

  Map<String, dynamic> toJson() => {
    'cpu_limit': cpuLimit,
    'gpu_limit': gpuLimit,
    'cpu_ceilings': cpuCeilings,
  };
}

class EngineDriverDiag {
  final String name;
  final bool isAsync;

  const EngineDriverDiag({required this.name, required this.isAsync});

  factory EngineDriverDiag.fromJson(Map<String, dynamic> json) =>
      EngineDriverDiag(
        name: _asString(json['name'], 'unknown'),
        isAsync: _asString(json['priority'], 'fast') == 'async',
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'priority': isAsync ? 'async' : 'fast',
  };
}

Map<String, dynamic> _asMap(Object? v) =>
    v is Map<String, dynamic> ? v : const {};

String _asString(Object? v, String fallback) =>
    v is String ? v : fallback;

int _asInt(Object? v, int fallback) =>
    v is int ? v : (v is num ? v.toInt() : fallback);

double _asDouble(Object? v, double fallback) =>
    v is double ? v : (v is num ? v.toDouble() : fallback);

bool _asBool(Object? v, bool fallback) => v is bool ? v : fallback;
