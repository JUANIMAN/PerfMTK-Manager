import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/perf_config/data/device_conf_parser.dart';

void main() {
  group('DeviceConfParser', () {
    const sampleDeviceConf = '''
# PerfMTK Hardware Configuration
SOC_NAME="Dimensity 8300-Ultra"
ARCH_TYPE="arm64"
GPU_TYPE="gpufreqv2"
TOTAL_POLICIES=3

POLICY_0_PATH="/sys/devices/system/cpu/cpufreq/policy0"
POLICY_0_CPUS="0 1 2 3"
POLICY_0_FREQS="400000 1000000 1500000 2000000"
POLICY_0_GOVERNORS="schedutil sugov_ext performance"
POLICY_0_MAX_FREQ="2000000"
POLICY_0_MIN_FREQ="400000"

POLICY_1_PATH="/sys/devices/system/cpu/cpufreq/policy4"
POLICY_1_CPUS="4 5 6"
POLICY_1_FREQS="600000 1200000 2400000"
POLICY_1_GOVERNORS="schedutil performance"
POLICY_1_MAX_FREQ="2400000"
POLICY_1_MIN_FREQ="600000"

POLICY_2_PATH="/sys/devices/system/cpu/cpufreq/policy7"
POLICY_2_CPUS="7"
POLICY_2_FREQS="800000 1600000 3200000"
POLICY_2_GOVERNORS="schedutil performance"
POLICY_2_MAX_FREQ="3200000"
POLICY_2_MIN_FREQ="800000"

GPU_OPP_TABLE="0:1400000 1:1200000 2:900000 3:500000"
GPU_GOVERNORS="simple_ondemand performance"

DVF_FREQS="1000 2000 3000"
DVF_GOVERNORS="simple_ondemand powersave"
DVF_AVAILABLE="true"

UFS_FREQS="100 200"
UFS_GOVERNORS="simple_ondemand"
UFS_AVAILABLE="true"

MAX_DISPLAY_FPS=120
MIN_DRAM_FREQ=1000
MAX_DRAM_FREQ=3000
MIN_GPU_FREQ_KHZ=500000
MAX_GPU_FREQ_KHZ=1400000
''';

    test('parses full device configuration correctly with OPP table', () {
      final config = DeviceConfParser.parse(sampleDeviceConf);

      expect(config.socName, equals('Dimensity 8300-Ultra'));
      expect(config.archType, equals('arm64'));
      expect(config.gpuType, equals('gpufreqv2'));
      expect(config.totalPolicies, equals(3));
      expect(config.policies.length, equals(3));

      // Policy 0
      expect(config.policies[0].cpus, equals([0, 1, 2, 3]));
      expect(config.policies[0].freqs, equals([400000, 1000000, 1500000, 2000000]));
      expect(config.policies[0].governors, equals(['schedutil', 'sugov_ext', 'performance']));
      expect(config.policies[0].maxFreq, equals(2000000));
      expect(config.policies[0].minFreq, equals(400000));

      // GPU OPP Table parsing (KHz sorted descending)
      expect(config.gpuFreqInKHz, isTrue);
      expect(config.gpuFreqs, equals([1400000, 1200000, 900000, 500000]));
      expect(config.gpuGovernors, equals(['simple_ondemand', 'performance']));

      // Devfreq and UFS
      expect(config.dvfAvailable, isTrue);
      expect(config.dvfFreqs, equals([1000, 2000, 3000]));
      expect(config.ufsAvailable, isTrue);
      expect(config.ufsFreqs, equals([100, 200]));

      // Display & bounds
      expect(config.maxDisplayFps, equals(120));
      expect(config.minDramFreq, equals(1000));
      expect(config.maxDramFreq, equals(3000));
      expect(config.minGpuFreqKhz, equals(500000));
      expect(config.maxGpuFreqKhz, equals(1400000));
    });

    test('parses legacy GPU_FREQS in Hz and converts to KHz', () {
      const legacyConf = '''
SOC_NAME="Legacy MTK"
TOTAL_POLICIES=0
GPU_FREQS="1400000000 900000000 500000000"
''';
      final config = DeviceConfParser.parse(legacyConf);
      expect(config.gpuFreqInKHz, isFalse);
      expect(config.gpuFreqs, equals([1400000, 900000, 500000]));
    });

    test('parses modern GPU_FREQS in KHz plus FPSGO_PATH, charge suspend, and descending DRAM', () {
      const modernConf = '''
SOC_NAME="mt6897"
TOTAL_POLICIES=0
GPU_FREQS="500000 900000 1400000"
DVF_FREQS="8533000000 4100000000 800000000"
FPSGO_PATH="/sys/kernel/fpsgo"
HAS_CHARGE_SUSPEND=true
HAS_DVFSRC_HELPER=true
TOTAL_RAM_MB=8192
''';
      final config = DeviceConfParser.parse(modernConf);
      expect(config.gpuFreqInKHz, isTrue);
      expect(config.gpuFreqs, equals([1400000, 900000, 500000]));
      expect(config.minGpuFreqKhz, equals(500000));
      expect(config.maxGpuFreqKhz, equals(1400000));
      expect(config.minDramFreq, equals(800000000));
      expect(config.maxDramFreq, equals(8533000000));
      expect(config.hasFpsgo, isTrue);
      expect(config.hasChargeSuspend, isTrue);
      expect(config.hasChargeBypass, isTrue);
      expect(config.hasDvfsrcHelper, isTrue);
      expect(config.totalRamMb, equals(8192));
    });

    test('generates cumulative CPUs when count format is provided', () {
      const countConf = '''
TOTAL_POLICIES=2
POLICY_0_CPUS="4"
POLICY_1_CPUS="4"
''';
      final config = DeviceConfParser.parse(countConf);
      expect(config.policies[0].cpus, equals([0, 1, 2, 3]));
      expect(config.policies[1].cpus, equals([4, 5, 6, 7]));
    });

    test('handles malformed quote and clamps excessive TOTAL_POLICIES safely', () {
      const badConf = '''
SOC_NAME="broken
TOTAL_POLICIES=999999
POLICY_0_CPUS="0 1 2 3"
''';
      final config = DeviceConfParser.parse(badConf);
      expect(config.socName, equals('"broken'));
      expect(config.totalPolicies, equals(16));
      expect(config.policies.length, equals(16));
      expect(config.policies[0].cpus, equals([0, 1, 2, 3]));
    });
  });
}
