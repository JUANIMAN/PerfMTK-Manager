import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/perf_config/data/perf_config_repository.dart';

import '../../../support/fakes.dart';

void main() {
  test(
    'enrichWithSysfsIfIncomplete preserves all NextGen, ged_kpi, and game_downscale flags',
    () async {
      final repo = PerfConfigRepository(gateway: fakeGateway());
      const incomplete = DeviceConfig(
        socName: 'mt6897',
        archType: '4+3+1',
        gpuType: 'gpufreqv2',
        totalPolicies: 1,
        policies: [
          CpuPolicy(
            index: 0,
            path: '/sys/devices/system/cpu/cpufreq/policy0',
            cpus: [0, 1, 2, 3],
            freqs: [2000000, 1000000],
            governors: ['sugov_ext'],
            maxFreq: 2000000,
            minFreq: 1000000,
          ),
        ],
        gpuFreqs: [], // Forces sysfs enrichment rebuild path
        gpuGovernors: ['simple_ondemand'],
        gpuFreqInKHz: true,
        dvfFreqs: [800000000, 4266000000],
        dvfGovernors: ['simple_ondemand'],
        dvfAvailable: true,
        ufsFreqs: [273000000],
        ufsGovernors: ['simple_ondemand'],
        ufsAvailable: true,
        hasEas: true,
        hasUclamp: true,
        hasGbe: true,
        hasFpsgo: true,
        hasChargeBypass: true,
        hasHardwareBypass: true,
        hasChargeSuspend: true,
        hasSmartFastCharge: true,
        hasBatteryCare: true,
        hasDvfsrcHelper: true,
        hasNetworkFqCodel: true,
        hasLmkdDynamic: true,
        hasPowerhook: true,
        hasThermalhook: true,
        hasTaskTurbo: true,
        hasSchedCtl: true,
        hasAdaptiveBudget: true,
        hasGedKpi: true,
        hasGameDownscale: true,
        totalRamMb: 12288,
        maxDisplayFps: 144,
        minDramFreq: 800000000,
        maxDramFreq: 4266000000,
        minGpuFreqKhz: 265000,
        maxGpuFreqKhz: 1400000,
      );

      final enriched = await repo.enrichWithSysfsIfIncomplete(incomplete);

      expect(enriched.hasEas, isTrue);
      expect(enriched.hasUclamp, isTrue);
      expect(enriched.hasGbe, isTrue);
      expect(enriched.hasFpsgo, isTrue);
      expect(enriched.hasChargeBypass, isTrue);
      expect(enriched.hasHardwareBypass, isTrue);
      expect(enriched.hasChargeSuspend, isTrue);
      expect(enriched.hasSmartFastCharge, isTrue);
      expect(enriched.hasBatteryCare, isTrue);
      expect(enriched.hasDvfsrcHelper, isTrue);
      expect(enriched.hasNetworkFqCodel, isTrue);
      expect(enriched.hasLmkdDynamic, isTrue);
      expect(enriched.hasPowerhook, isTrue);
      expect(enriched.hasThermalhook, isTrue);
      expect(enriched.hasTaskTurbo, isTrue);
      expect(enriched.hasSchedCtl, isTrue);
      expect(enriched.hasAdaptiveBudget, isTrue);
      expect(enriched.hasGedKpi, isTrue);
      expect(enriched.hasGameDownscale, isTrue);
      expect(enriched.totalRamMb, equals(12288));
      expect(enriched.maxDisplayFps, equals(144));
      expect(enriched.minDramFreq, equals(800000000));
      expect(enriched.maxDramFreq, equals(4266000000));
      expect(enriched.minGpuFreqKhz, equals(265000));
      expect(enriched.maxGpuFreqKhz, equals(1400000));
    },
  );
}
