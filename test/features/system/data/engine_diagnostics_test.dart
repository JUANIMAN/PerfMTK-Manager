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
      expect(diag.drivers, isEmpty);

      final san = diag.toSanitizedJson();
      final sanFsm = san['fsm'];
      if (sanFsm is Map<String, dynamic>) {
        expect(sanFsm['current_app'], 'none');
      }
    });
  });
}
