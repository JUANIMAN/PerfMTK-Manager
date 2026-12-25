import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/system/data/models/engine_diagnostics.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/session_profiler_provider.dart';

SystemState _sys({
  ProfileType profile = ProfileType.performance,
  bool screenOn = true,
  int? gameFps,
  double? powerW,
  double? socTempC,
  int? battTempC,
}) {
  return SystemState(
    currentProfile: profile,
    thermalState: ThermalState.disabled,
    screenOn: screenOn,
    gameFps: gameFps,
    chargePowerW: powerW,
    socTempC: socTempC,
    batteryTempC: battTempC,
  );
}

EngineDiagnostics _diag({
  double? cpuTempC,
  int cpuLimit = 0,
  int clamps = 0,
  double psiFull = 0.0,
  String abMode = 'normal',
  int abCurFps = 0,
}) {
  return EngineDiagnostics(
    version: '1.0',
    uptimeMs: 10000,
    cpuTempC: cpuTempC,
    fsm: const EngineFsmDiag(
      display: 'DISPLAY_ON',
      policy: 'POLICY_APP_RULE',
      fgState: 'FG_ACTIVE',
      thermal: 'THERMAL_NORMAL',
      transitionSeq: 1,
      activeProfile: 'performance',
      defaultProfile: 'balanced',
      screenOffProfile: 'powersave+',
      currentApp: '',
      pendingApp: '',
    ),
    io: const EngineIoDiag(
      writeOk: 10,
      writeErr: 0,
      readOk: 20,
      readErr: 0,
      recentErrors: [],
    ),
    eventQueue: const EngineQueueDiag(
      pending: 0,
      capacity: 32,
      pushed: 1,
      dropped: 0,
    ),
    asyncWorker: const EngineAsyncWorkerDiag(
      jobsProfile: 1,
      jobsSafety: 0,
      jobsThermal: 0,
      jobsCompaction: 0,
      lastProfileMs: 10,
      maxProfileMs: 10,
    ),
    powerhook: const EnginePowerHookDiag(
      wrapped: true,
      active: true,
      abiVersion: 4,
      halPid: 1000,
      flags: 0,
    ),
    mcupm: EngineMcupmDiag(cpuLimit: cpuLimit),
    renderBooster: EngineRenderBoosterDiag(fpsgoClampDetected: clamps),
    lmkd: EngineLmkdDiag(psiFull: psiFull),
    adaptiveBudget: EngineAdaptiveBudgetDiag(
      enabled: true,
      active: abMode != 'normal' && abMode != 'off',
      mode: abMode,
      cpuTempC: cpuTempC,
      curFps: abCurFps,
    ),
    drivers: const [],
  );
}

void main() {
  test('accumulates performance session metrics and emits warning/rescue tips', () {
    final tracker = SessionProfilerTracker();
    final t0 = DateTime.utc(2026, 12, 24, 12, 0, 0);

    // Non-performance sample should not start a session.
    tracker.recordSample(
      sys: _sys(profile: ProfileType.balanced, gameFps: 60, powerW: 2.0),
      diag: _diag(cpuTempC: 45.0),
      timestamp: t0,
    );
    expect(tracker.isRunning, isFalse);
    expect(tracker.lastCompleted, isNull);

    // Enter performance: 4 samples over 30 seconds.
    tracker.recordSample(
      sys: _sys(gameFps: 60, powerW: 4.0, socTempC: 70.0, battTempC: 36),
      diag: _diag(cpuTempC: 78.0, cpuLimit: 0, clamps: 2, psiFull: 4.0, abMode: 'lobby'),
      timestamp: t0.add(const Duration(seconds: 10)),
    );
    tracker.recordSample(
      sys: _sys(gameFps: 58, powerW: 6.0, socTempC: 74.0, battTempC: 38),
      diag: _diag(cpuTempC: 89.5, cpuLimit: 1, clamps: 4, psiFull: 12.5, abMode: 'anti_mcupm'),
      timestamp: t0.add(const Duration(seconds: 20)),
    );
    tracker.recordSample(
      sys: _sys(gameFps: null, powerW: 5.0, socTempC: 72.0, battTempC: 39),
      diag: _diag(cpuTempC: 84.0, cpuLimit: 0, clamps: 5, psiFull: 8.0, abMode: 'cpu_balance', abCurFps: 56),
      timestamp: t0.add(const Duration(seconds: 30)),
    );
    tracker.recordSample(
      sys: _sys(gameFps: 62, powerW: 5.0, socTempC: 73.0, battTempC: 39),
      diag: _diag(cpuTempC: 80.0, cpuLimit: 0, clamps: 5, psiFull: 6.0, abMode: 'normal'),
      timestamp: t0.add(const Duration(seconds: 40)),
    );

    expect(tracker.isRunning, isTrue);

    // Leaving performance stops the session and saves lastCompleted.
    final done = tracker.recordSample(
      sys: _sys(profile: ProfileType.balanced),
      diag: _diag(cpuTempC: 50.0),
      timestamp: t0.add(const Duration(seconds: 45)),
    );

    expect(done.activeSession, isNull);
    final summary = done.lastCompleted!;
    expect(summary.isActive, isFalse);
    expect(summary.sampleCount, 4);
    expect(summary.duration, const Duration(seconds: 35));
    expect(summary.avgFps, closeTo((60 + 58 + 56 + 62) / 4.0, 0.01));
    expect(summary.avgPowerW, closeTo(5.0, 0.01));
    expect(summary.peakSocTempC, 74.0);
    expect(summary.peakCpuTempC, 89.5);
    expect(summary.peakBatteryTempC, 39);
    expect(summary.mcupmThrottledPct, closeTo(25.0, 0.01));
    expect(summary.fpsgoClampsRescued, 3); // 5 - 2
    expect(summary.peakPsiFull, 12.5);
    expect(summary.adaptiveEngaged, isTrue);
    expect(
      summary.adaptiveModes,
      containsAll(['lobby', 'anti_mcupm', 'cpu_balance']),
    );
    expect(
      summary.tips,
      containsAll([
        SessionTipKind.mcupmThrottle,
        SessionTipKind.highPsiFull,
        SessionTipKind.fpsgoClampsRescued,
      ]),
    );
    expect(summary.tips, isNot(contains(SessionTipKind.healthy)));
  });

  test('healthy session emits healthy tip and screen-off completes session', () {
    final tracker = SessionProfilerTracker();
    final t0 = DateTime.utc(2026, 12, 24, 13, 0, 0);

    tracker.recordSample(
      sys: _sys(gameFps: 120, powerW: 3.5, socTempC: 55.0, battTempC: 33),
      diag: _diag(cpuTempC: 60.0, cpuLimit: 0, clamps: 0, psiFull: 1.0),
      timestamp: t0,
    );
    tracker.recordSample(
      sys: _sys(screenOn: false),
      timestamp: t0.add(const Duration(seconds: 15)),
    );

    expect(tracker.isRunning, isFalse);
    final summary = tracker.lastCompleted!;
    expect(summary.sampleCount, 1);
    expect(summary.avgFps, 120.0);
    expect(summary.fpsgoClampsRescued, 0);
    expect(summary.adaptiveEngaged, isFalse);
    expect(summary.tips, [SessionTipKind.healthy]);
  });

  test('daemon restart counter reset does not produce negative clamp delta', () {
    final tracker = SessionProfilerTracker();
    final t0 = DateTime.utc(2026, 12, 24, 14, 0, 0);

    tracker.recordSample(
      sys: _sys(gameFps: 60),
      diag: _diag(clamps: 10),
      timestamp: t0,
    );
    tracker.recordSample(
      sys: _sys(gameFps: 60),
      diag: _diag(clamps: 2),
      timestamp: t0.add(const Duration(seconds: 5)),
    );
    final summary = tracker.stopSession(t0.add(const Duration(seconds: 10)))!;
    expect(summary.fpsgoClampsRescued, 0);
  });
}
