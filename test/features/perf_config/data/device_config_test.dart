import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/perf_config/data/device_config.dart';

void main() {
  group('DeviceConfig.fromJson', () {
    const capsJson = {
      'version': '16.1',
      'soc': {
        'name': 'mt6897',
        'arch': '4+3+1',
        'gpu_type': 'gpufreqv2',
        'ppm_version': 'none',
      },
      'features': {
        'eas': true,
        'uclamp': true,
        'dram_dvfs': true,
        'gbe': true,
        'fpsgo': true,
        'charge_bypass': true,
        'battery_care': true,
        'ufs': true,
      },
      'total_policies': 3,
      'cpu_policies': [
        {
          'id': 0,
          'cluster_name': 'Little Cluster',
          'cpu_label': 'cpu0-3',
          'path': '/sys/devices/system/cpu/cpufreq/policy0',
          'min_freq': 480000,
          'max_freq': 2200000,
          'cpus': [0, 1, 2, 3],
          'available_freqs': [2200000, 2100000, 480000],
          'available_governors': ['sugov_ext', 'schedutil'],
        },
        {
          'id': 1,
          'cluster_name': 'Mid Cluster',
          'cpu_label': 'cpu4-6',
          'path': '/sys/devices/system/cpu/cpufreq/policy4',
          'min_freq': 400000,
          'max_freq': 3200000,
          'cpus': [4, 5, 6],
          'available_freqs': [3200000, 2800000, 400000],
          'available_governors': ['sugov_ext', 'schedutil'],
        },
      ],
      'gpu': {
        'type': 'gpufreqv2',
        'freq_unit': 'kHz',
        'has_governor': false,
        'available_freqs': [1400000, 1222000, 265000],
        'available_governors': ['simple_ondemand'],
      },
      'dram': {
        'available': true,
        'available_freqs': [800000000, 2133000000],
        'available_governors': ['simple_ondemand'],
      },
      'ufs': {
        'available': true,
        'available_freqs': [273000000, 458333313],
        'available_governors': ['simple_ondemand'],
      },
    };

    test('parses full capabilities JSON correctly', () {
      final config = DeviceConfig.fromJson(capsJson);

      expect(config.socName, equals('mt6897'));
      expect(config.archType, equals('4+3+1'));
      expect(config.gpuType, equals('gpufreqv2'));
      expect(config.totalPolicies, equals(3));
      expect(config.policies.length, equals(2));

      // Policy 0
      expect(config.policies[0].index, equals(0));
      expect(config.policies[0].clusterName, equals('Little Cluster'));
      expect(config.policies[0].cpuLabel, equals('cpu0-3'));
      expect(config.policies[0].minFreq, equals(480000));
      expect(config.policies[0].maxFreq, equals(2200000));
      expect(config.policies[0].freqs, equals([2200000, 2100000, 480000]));
      expect(config.policies[0].governors, equals(['sugov_ext', 'schedutil']));

      // Features
      expect(config.hasEas, isTrue);
      expect(config.hasUclamp, isTrue);
      expect(config.hasGbe, isTrue);
      expect(config.hasFpsgo, isTrue);
      expect(config.hasChargeBypass, isTrue);
      expect(config.hasHardwareBypass, isTrue);
      expect(config.hasSmartFastCharge, isTrue);
      expect(config.hasBatteryCare, isTrue);

      // GPU
      expect(config.gpuFreqs, equals([1400000, 1222000, 265000]));
      expect(config.gpuGovernors, equals(['simple_ondemand']));
      expect(config.gpuFreqInKHz, isTrue);

      // DRAM
      expect(config.dvfAvailable, isTrue);
      expect(config.dvfFreqs, equals([800000000, 2133000000]));

      // UFS
      expect(config.ufsAvailable, isTrue);
      expect(config.ufsFreqs, equals([273000000, 458333313]));
    });

    test('handles daemon v16.4 smart_fast_charge and charge_suspend without hardware bypass', () {
      const v164Json = {
        'version': '16.4',
        'soc': {'name': 'mt6897'},
        'features': {
          'eas': true,
          'uclamp': true,
          'charge_bypass': false,
          'charge_suspend': true,
          'smart_fast_charge': true,
          'battery_care': true,
        },
      };

      final config = DeviceConfig.fromJson(v164Json);
      expect(config.hasChargeBypass, isTrue);
      expect(config.hasHardwareBypass, isFalse);
      expect(config.hasSmartFastCharge, isTrue);
      expect(config.hasBatteryCare, isTrue);
    });

    test('handles missing or partial feature flags safely', () {
      const partialJson = {
        'soc': {'name': 'mt6768'},
        'features': {
          'eas': false,
          'gbe': false,
          'charge_bypass': false,
        },
      };

      final config = DeviceConfig.fromJson(partialJson);
      expect(config.socName, equals('mt6768'));
      expect(config.hasEas, isFalse);
      expect(config.hasGbe, isFalse);
      expect(config.hasChargeBypass, isFalse);
      expect(config.hasHardwareBypass, isFalse);
      expect(config.policies, isEmpty);
      expect(config.gpuFreqs, isEmpty);
      expect(config.maxDisplayFps, equals(120));
    });

    test('parses display max_fps from display block correctly', () {
      const displayJson = {
        'soc': {'name': 'mt6897', 'total_ram_mb': 8192},
        'features': {
          'charge_bypass': false,
          'charge_suspend': true,
          'dvfsrc_helper': true,
        },
        'gpu': {
          'available_freqs': [500000, 1400000, 900000],
        },
        'dram': {
          'available_freqs': [8533000000, 800000000, 3094000000],
        },
        'display': {'max_fps': 144},
      };
      final config = DeviceConfig.fromJson(displayJson);
      expect(config.maxDisplayFps, equals(144));
      expect(config.totalRamMb, equals(8192));
      expect(config.hasChargeSuspend, isTrue);
      expect(config.hasDvfsrcHelper, isTrue);
      expect(config.minGpuFreqKhz, equals(500000));
      expect(config.maxGpuFreqKhz, equals(1400000));
      expect(config.minDramFreq, equals(800000000));
      expect(config.maxDramFreq, equals(8533000000));
    });

    test('parses NextGen additive feature flags and defaults legacy payloads to false', () {
      const nextGenJson = {
        'version': '16.5',
        'soc': {'name': 'mt6897'},
        'features': {
          'eas': true,
          'uclamp': true,
          'network_fq_codel': true,
          'lmkd_dynamic': true,
          'powerhook': true,
          'thermalhook': true,
          'task_turbo': true,
          'sched_ctl': true,
          'adaptive_budget': true,
        },
      };

      final modern = DeviceConfig.fromJson(nextGenJson);
      expect(modern.hasNetworkFqCodel, isTrue);
      expect(modern.hasLmkdDynamic, isTrue);
      expect(modern.hasPowerhook, isTrue);
      expect(modern.hasThermalhook, isTrue);
      expect(modern.hasTaskTurbo, isTrue);
      expect(modern.hasSchedCtl, isTrue);
      expect(modern.hasAdaptiveBudget, isTrue);

      final legacy = DeviceConfig.fromJson(capsJson);
      expect(legacy.hasNetworkFqCodel, isFalse);
      expect(legacy.hasLmkdDynamic, isFalse);
      expect(legacy.hasPowerhook, isFalse);
      expect(legacy.hasThermalhook, isFalse);
      expect(legacy.hasTaskTurbo, isFalse);
      expect(legacy.hasSchedCtl, isFalse);
      expect(legacy.hasAdaptiveBudget, isFalse);

      final malformed = DeviceConfig.fromJson({
        'soc': 'bad',
        'features': {'network_fq_codel': 'yes'},
        'cpu_policies': ['bad'],
        'gpu': {'available_freqs': ['bad', 700000]},
      });
      expect(malformed.socName, equals('Unknown'));
      expect(malformed.hasNetworkFqCodel, isFalse);
      expect(malformed.policies, isEmpty);
      expect(malformed.gpuFreqs, equals([700000]));

      final empty = DeviceConfig.empty();
      expect(empty.hasNetworkFqCodel, isFalse);
      expect(empty.hasLmkdDynamic, isFalse);
      expect(empty.hasPowerhook, isFalse);
      expect(empty.hasThermalhook, isFalse);
      expect(empty.hasTaskTurbo, isFalse);
      expect(empty.hasSchedCtl, isFalse);
      expect(empty.hasAdaptiveBudget, isFalse);
      expect(empty.hasGedKpi, isFalse);
      expect(empty.hasGameDownscale, isFalse);
    });

    test('parses ged_kpi and game_downscale with false defaults on legacy daemons', () {
      const v183Json = {
        'version': '18.3',
        'soc': {'name': 'mt6897'},
        'features': {
          'eas': true,
          'uclamp': true,
          'ged_kpi': true,
          'game_downscale': true,
        },
      };

      final modern = DeviceConfig.fromJson(v183Json);
      expect(modern.hasGedKpi, isTrue);
      expect(modern.hasGameDownscale, isTrue);

      final legacy = DeviceConfig.fromJson(capsJson);
      expect(legacy.hasGedKpi, isFalse);
      expect(legacy.hasGameDownscale, isFalse);
    });

    test('uses cluster_name from JSON instead of hardcoding index 1 as Mid Cluster', () {
      const sixPlusTwo = {
        'soc': {'name': 'mt6785', 'arch': '6+2'},
        'total_policies': 2,
        'cpu_policies': [
          {
            'id': 0,
            'cluster_name': 'Little Cluster',
            'path': '/sys/devices/system/cpu/cpufreq/policy0',
            'cpus': [0, 1, 2, 3, 4, 5],
            'available_freqs': [2000000, 500000],
            'available_governors': ['schedutil'],
          },
          {
            'id': 1,
            'cluster_name': 'Big Cluster',
            'path': '/sys/devices/system/cpu/cpufreq/policy6',
            'cpus': [6, 7],
            'available_freqs': [2050000, 774000],
            'available_governors': ['schedutil'],
          },
        ],
      };

      final cfg = DeviceConfig.fromJson(sixPlusTwo);
      expect(cfg.policies[0].clusterName, equals('Little Cluster'));
      expect(cfg.policies[1].clusterName, equals('Big Cluster'));
    });
  });
}
