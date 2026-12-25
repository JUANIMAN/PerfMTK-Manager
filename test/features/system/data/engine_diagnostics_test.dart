import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/system/data/models/engine_diagnostics.dart';

void main() {
  group('EngineDiagnostics', () {
    test('parses full DIAG_JSON payload and sanitizes app identifiers', () {
      final raw = <String, dynamic>{
        'version': '2.5.0',
        'uptime_ms': 42000,
        'fsm': <String, dynamic>{
          'display': 'DISPLAY_ON',
          'policy': 'POLICY_APP_RULE',
          'fg_state': 'FG_ACTIVE',
          'thermal': 'THERMAL_SOFT_THROTTLED',
          'transition_seq': 19,
          'active_profile': 'performance',
          'default_profile': 'balanced',
          'screen_off_profile': 'powersave+',
          'current_app': 'com.secret.game',
          'fg_pid': 4321,
          'pending_app': 'com.other.app',
          'debounce_ms': 3000,
          'soc_temp_c': 68.5,
          'batt_temp_c': 39.0,
          'charging': true,
          'usb_present': true,
          'has_app_rule': true,
        },
        'io': <String, dynamic>{
          'write_ok': 200,
          'write_err': 2,
          'read_ok': 600,
          'read_err': 1,
          'last_errno': 13,
          'last_err_path': '/sys/kernel/denied',
          'recent_errors': [
            <String, dynamic>{
              'path': '/sys/kernel/denied',
              'errno': 13,
              'op': 'write',
              'count': 2,
              'last_ms': 39000,
            },
          ],
        },
        'event_queue': <String, dynamic>{
          'pending': 1,
          'capacity': 32,
          'pushed': 80,
          'dropped': 0,
        },
        'async_worker': <String, dynamic>{
          'jobs_profile': 10,
          'jobs_safety': 12,
          'jobs_thermal': 1,
          'jobs_compaction': 2,
          'last_profile_ms': 9,
          'max_profile_ms': 24,
          'slowest_driver': 'Display & Refresh Rate',
          'slowest_driver_ms': 8,
        },
        'fast_path': <String, dynamic>{
          'last_ms': 2,
          'max_ms': 5,
          'slowest_driver': 'CPU & EAS Driver',
          'slowest_driver_ms': 1,
        },
        'powerhook': <String, dynamic>{
          'wrapped': true,
          'active': true,
          'abi_version': 2,
          'hal_pid': 999,
          'flags': 7,
        },
        'thermalhook': <String, dynamic>{
          'wrapped': true,
          'active': true,
          'hal_pid': 1039,
          'guard': 1,
        },
        'mcupm': <String, dynamic>{
          'cpu_limit': 0,
          'gpu_limit': 0,
          'cpu_ceilings': '2200/3200/3350 MHz',
        },
        'cpu_temp_c': 61.5,
        'render_booster': <String, dynamic>{
          'restore_skipped_external': 3,
          'restore_skipped_reused': 5,
          'arbiter_reverts': 2,
          'arbiter_backoffs': 1,
          'irq_steered': 7,
          'fpsgo_clamp_detected': 4,
          'fpsgo_rt_zombies': 2,
          'yielded_external': 1,
          'flags_mask': 255,
          'policy_mode': 'v3',
        },
        'lmkd': <String, dynamic>{
          'supported': true,
          'active': true,
          'rolled_back': false,
          'reason': '',
          'applies': 6,
          'reinits': 1,
          'rollbacks': 0,
          'zram_x10': 25,
          'ratio': 100,
          'low_pct': 15,
          'psi_p': 70,
          'psi_c': 700,
          'thr': 30,
          'psi_full': 1.25,
        },
        'adaptive_budget': <String, dynamic>{
          'enabled': true,
          'active': true,
          'mode': 'anti_mcupm',
          'cpu_temp_c': 72.3,
          't_gpu_ms': 11.42,
          'cur_fps': 58,
          'target_fps': 60,
          'gpu_floor_opp_relaxed': true,
          'dcs_allowed': true,
          'cpu_opp_trim_steps': 2,
          'ufs_clkgate_relaxed': true,
          'dma_lat_relaxed': false,
        },
        'drivers': [
          <String, dynamic>{'name': 'CPU & EAS Driver', 'priority': 'fast'},
          <String, dynamic>{
            'name': 'Smart Charge & Thermal',
            'priority': 'async',
          },
        ],
      };

      final diag = EngineDiagnostics.fromJson(raw);

      expect(diag.version, '2.5.0');
      expect(diag.uptimeMs, 42000);
      expect(diag.fsm.display, 'DISPLAY_ON');
      expect(diag.fsm.policy, 'POLICY_APP_RULE');
      expect(diag.fsm.thermal, 'THERMAL_SOFT_THROTTLED');
      expect(diag.fsm.currentApp, 'com.secret.game');
      expect(diag.io.writeOk, 200);
      expect(diag.io.recentErrors.length, 1);
      expect(diag.io.recentErrors.first.errno, 13);
      expect(diag.eventQueue.pushed, 80);
      expect(diag.asyncWorker.jobsProfile, 10);
      expect(diag.asyncWorker.maxProfileMs, 24);
      expect(diag.asyncWorker.slowestDriver, 'Display & Refresh Rate');
      expect(diag.fastPath.lastMs, 2);
      expect(diag.fastPath.slowestDriver, 'CPU & EAS Driver');
      expect(diag.powerhook.wrapped, isTrue);
      expect(diag.thermalhook.wrapped, isTrue);
      expect(diag.thermalhook.active, isTrue);
      expect(diag.thermalhook.halPid, 1039);
      expect(diag.thermalhook.guard, 1);
      expect(diag.mcupm.cpuLimit, 0);
      expect(diag.mcupm.gpuLimit, 0);
      expect(diag.mcupm.cpuCeilings, '2200/3200/3350 MHz');
      expect(diag.cpuTempC, 61.5);
      expect(diag.renderBooster.restoreSkippedExternal, 3);
      expect(diag.renderBooster.restoreSkippedReused, 5);
      expect(diag.renderBooster.arbiterReverts, 2);
      expect(diag.renderBooster.arbiterBackoffs, 1);
      expect(diag.renderBooster.irqSteered, 7);
      expect(diag.renderBooster.fpsgoClampDetected, 4);
      expect(diag.renderBooster.fpsgoRtZombies, 2);
      expect(diag.renderBooster.yieldedExternal, 1);
      expect(diag.renderBooster.flagsMask, 255);
      expect(diag.renderBooster.policyMode, 'v3');
      expect(diag.lmkd.supported, isTrue);
      expect(diag.lmkd.active, isTrue);
      expect(diag.lmkd.rolledBack, isFalse);
      expect(diag.lmkd.reason, '');
      expect(diag.lmkd.applies, 6);
      expect(diag.lmkd.reinits, 1);
      expect(diag.lmkd.rollbacks, 0);
      expect(diag.lmkd.zramX10, 25);
      expect(diag.lmkd.ratio, 100);
      expect(diag.lmkd.lowPct, 15);
      expect(diag.lmkd.psiP, 70);
      expect(diag.lmkd.psiC, 700);
      expect(diag.lmkd.thr, 30);
      expect(diag.lmkd.psiFull, 1.25);
      expect(diag.adaptiveBudget.enabled, isTrue);
      expect(diag.adaptiveBudget.active, isTrue);
      expect(diag.adaptiveBudget.mode, 'anti_mcupm');
      expect(diag.adaptiveBudget.cpuTempC, 72.3);
      expect(diag.adaptiveBudget.tGpuMs, 11.42);
      expect(diag.adaptiveBudget.curFps, 58);
      expect(diag.adaptiveBudget.targetFps, 60);
      expect(diag.adaptiveBudget.gpuFloorOppRelaxed, isTrue);
      expect(diag.adaptiveBudget.dcsAllowed, isTrue);
      expect(diag.adaptiveBudget.cpuOppTrimSteps, 2);
      expect(diag.adaptiveBudget.ufsClkgateRelaxed, isTrue);
      expect(diag.adaptiveBudget.dmaLatRelaxed, isFalse);
      expect(diag.drivers.length, 2);
      expect(diag.drivers[0].isAsync, isFalse);
      expect(diag.drivers[1].isAsync, isTrue);

      final sanitized = diag.toSanitizedJson();
      final sanFsm = sanitized['fsm'] as Map<String, dynamic>;
      expect(sanFsm['current_app'], '<redacted>');
      expect(sanFsm['pending_app'], '<redacted>');
      // Original raw map stays intact
      expect((raw['fsm'] as Map<String, dynamic>)['current_app'], 'com.secret.game');
    });

    test('tolerates partial/malformed fields gracefully without throwing', () {
      final diag = EngineDiagnostics.fromJson(<String, dynamic>{
        'version': 123,
        'fsm': 'bad',
        'io': <String, dynamic>{
          'write_ok': 'bad',
          'recent_errors': ['bad'],
        },
        'drivers': ['bad'],
      });

      expect(diag.version, '');
      expect(diag.fsm.display, 'UNKNOWN');
      expect(diag.io.writeOk, 0);
      expect(diag.io.recentErrors, isEmpty);
      expect(diag.thermalhook.wrapped, isFalse);
      expect(diag.thermalhook.halPid, -1);
      expect(diag.mcupm.cpuCeilings, '');
      expect(diag.cpuTempC, isNull);
      expect(diag.renderBooster.restoreSkippedExternal, 0);
      expect(diag.renderBooster.restoreSkippedReused, 0);
      expect(diag.renderBooster.fpsgoClampDetected, 0);
      expect(diag.renderBooster.fpsgoRtZombies, 0);
      expect(diag.renderBooster.yieldedExternal, 0);
      expect(diag.renderBooster.flagsMask, 0);
      expect(diag.renderBooster.policyMode, '');
      expect(diag.lmkd.supported, isFalse);
      expect(diag.lmkd.active, isFalse);
      expect(diag.lmkd.rolledBack, isFalse);
      expect(diag.lmkd.reason, '');
      expect(diag.lmkd.psiFull, 0.0);
      expect(diag.adaptiveBudget.enabled, isFalse);
      expect(diag.adaptiveBudget.active, isFalse);
      expect(diag.adaptiveBudget.mode, 'off');
      expect(diag.adaptiveBudget.cpuTempC, isNull);
      expect(diag.adaptiveBudget.tGpuMs, 0.0);
      expect(diag.adaptiveBudget.curFps, 0);
      expect(diag.adaptiveBudget.targetFps, 0);
      expect(diag.adaptiveBudget.gpuFloorOppRelaxed, isFalse);
      expect(diag.adaptiveBudget.dcsAllowed, isFalse);
      expect(diag.adaptiveBudget.cpuOppTrimSteps, 0);
      expect(diag.adaptiveBudget.ufsClkgateRelaxed, isFalse);
      expect(diag.adaptiveBudget.dmaLatRelaxed, isFalse);
      expect(diag.drivers, isEmpty);

      final san = diag.toSanitizedJson();
      final sanFsm = san['fsm'];
      if (sanFsm is Map<String, dynamic>) {
        expect(sanFsm['current_app'], 'none');
      }
    });

    test('treats negative cpu_temp_c and absent NextGen blocks safely', () {
      final diag = EngineDiagnostics.fromJson(<String, dynamic>{
        'version': '2.4.0',
        'cpu_temp_c': -1.0,
        'render_booster': 'bad',
        'lmkd': null,
        'adaptive_budget': <String, dynamic>{
          'cpu_temp_c': -1.0,
        },
      });

      expect(diag.cpuTempC, isNull);
      expect(diag.adaptiveBudget.cpuTempC, isNull);
      expect(diag.renderBooster.policyMode, '');
      expect(diag.lmkd.supported, isFalse);

      final fallback = EngineDiagnostics(
        version: '2.5.0',
        uptimeMs: 100,
        fsm: const EngineFsmDiag(),
        io: const EngineIoDiag(),
        eventQueue: const EngineQueueDiag(),
        asyncWorker: const EngineAsyncWorkerDiag(),
        powerhook: const EnginePowerHookDiag(),
        drivers: const [],
      );
      final san = fallback.toSanitizedJson();
      expect(san.containsKey('cpu_temp_c'), isFalse);
      expect(san['render_booster'], isA<Map<String, dynamic>>());
      expect(san['lmkd'], isA<Map<String, dynamic>>());
      expect(san['adaptive_budget'], isA<Map<String, dynamic>>());
    });
  });
}
