import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/perf_config/data/profile_conf_parser.dart';

void main() {
  group('ProfileConfParser', () {
    const sampleProfileConf = '''
# BALANCED Profile Configuration
# Balance between performance and battery life

[CPU]
GOVERNOR="schedutil schedutil performance"
DOWN_RATE_LIMIT_US="1000 1000 2000"
UP_RATE_LIMIT_US="500 500 1000"
CORE_CONFIG="cpu0:4:4|cpu4:3:2|cpu7:1:0"
MAX_FREQS="2000000 2400000 3200000"
MIN_FREQS="400000 600000 800000"
SCHED_ENERGY_AWARE=1
LATENCY_SENSITIVE=0

[UCLAMP]
UCLAMP_MIN_TOP_APP=20
UCLAMP_MAX_TOP_APP=100
UCLAMP_MIN_FG=10
UCLAMP_MAX_FG=80

[GPU]
# GPU_FREQ: [265000 - 1400000]=(Fix GPU Frequency), -1=(re-enable GPU DVFS)
GPU_FREQ=900000
GPU_MIN_FREQ=650000
GPU_MAX_FREQ=1400000
GPU_GOVERNOR="simple_ondemand"
GED_DVFS_MARGIN=10
GED_LOADING_STEP=5
GED_BOOST_LEVEL=1
GED_SMART_BOOST=1
GED_BOOST_ENABLE=1

[DEVFREQ]
DVF_GOVERNOR="simple_ondemand"
DVF_MIN_FREQ=1000
DVF_MAX_FREQ=3000

[UFS]
UFS_GOVERNOR="simple_ondemand"
UFS_CLK_ENABLE=1

[FPSGO]
FORCE_ONOFF=2
BOOST_TA=1
FBT_BHR_OPP=15
RESCUE_ENABLE=1
ULTRA_RESCUE=1
CPUMASK_HEAVY=240
FILTER_F_KMIN=1
DOWN_THROTTLE=0

[GBE]
GBE_ENABLE=1
GBE_THRM_HDRM=25
MAGT_CURRENT_AVG=1000
MAGT_CURRENT_MAX=1200
MAGT_FPSDROP_THRS=1

[THERMAL_CHARGE]
BYPASS_CHARGE_THROTTLE=true
HARDWARE_CHARGE_BYPASS=true
GENTLE_CHARGE_MA=500
UNLOCK_FPS_THERMAL=true
DISABLE_THERMAL_SERVICES=true
BATTERY_TEMP_LIMIT=46
BYPASS_MIN_BATT_PCT=25

[DISPLAY]
REFRESH_RATE=120

[THERMAL_GUARDIAN]
ENABLE=true
TEMP_TARGET=44
STEP_DOWN_MAX=1
UCLAMP_STEP_PCT=5

[VM]
SWAPPINESS=100
STAT_INTERVAL=10
WATERMARK_SCALE_FACTOR=150
MGLRU=true
MGLRU_MIN_TTL_MS=1000
COMPACTION_PROACTIVENESS=20

[TOUCH]
GAME_MODE=true
THP_SMOOTH=true
TOUCH_DOWN_THRESHOLD=10
TOUCH_MOVE_THRESHOLD=20
''';

    test('parses all sections of profile configuration correctly', () {
      final config = ProfileConfParser.parse(sampleProfileConf);

      // CPU
      expect(config.cpu.governors, equals(['schedutil', 'schedutil', 'performance']));
      expect(config.cpu.downRateLimitUs, equals([1000, 1000, 2000]));
      expect(config.cpu.upRateLimitUs, equals([500, 500, 1000]));
      expect(config.cpu.coreConfig.length, equals(3));
      expect(config.cpu.coreConfig[0].cpuId, equals('cpu0'));
      expect(config.cpu.coreConfig[0].totalCores, equals(4));
      expect(config.cpu.coreConfig[0].onlineCores, equals(4));
      expect(config.cpu.maxFreqs, equals([2000000, 2400000, 3200000]));
      expect(config.cpu.minFreqs, equals([400000, 600000, 800000]));
      expect(config.cpu.schedEnergyAware, equals(1));
      expect(config.cpu.latencySensitive, equals(0));

      // UCLAMP
      expect(config.uclamp.uclampMinTopApp, equals(20));
      expect(config.uclamp.uclampMaxTopApp, equals(100));
      expect(config.uclamp.uclampMinFg, equals(10));
      expect(config.uclamp.uclampMaxFg, equals(80));

      // GPU
      expect(config.gpu.gpuFreq, equals(900000));
      expect(config.gpu.gpuMinFreq, equals(650000));
      expect(config.gpu.gpuMaxFreq, equals(1400000));
      expect(config.gpu.gpuGovernor, equals('simple_ondemand'));
      expect(config.gpu.gedDvfsMargin, equals(10));
      expect(config.gpu.gedLoadingStep, equals(5));
      expect(config.gpu.gedBoostLevel, equals(1));
      expect(config.gpu.gedSmartBoost, equals(1));
      expect(config.gpu.gedBoostEnable, equals(1));

      // DEVFREQ & UFS
      expect(config.devfreq.dvfGovernor, equals('simple_ondemand'));
      expect(config.devfreq.dvfMinFreq, equals(1000));
      expect(config.devfreq.dvfMaxFreq, equals(3000));
      expect(config.ufs.ufsGovernor, equals('simple_ondemand'));
      expect(config.ufs.ufsClkEnable, equals(1));

      // FPSGO & GBE
      expect(config.fpsgo.forceOnOff, equals(2));
      expect(config.fpsgo.boostTa, equals(1));
      expect(config.fpsgo.fbtBhrOpp, equals(15));
      expect(config.fpsgo.rescueEnable, equals(1));
      expect(config.fpsgo.ultraRescue, equals(1));
      expect(config.fpsgo.cpumaskHeavy, equals(240));
      expect(config.fpsgo.filterFKmin, equals(1));
      expect(config.fpsgo.downThrottle, equals(0));
      expect(config.gbe.gbeEnable, equals(1));
      expect(config.gbe.gbeThrmHdrm, equals(25));
      expect(config.gbe.magtCurrentAvg, equals(1000));
      expect(config.gbe.magtCurrentMax, equals(1200));
      expect(config.gbe.magtFpsdropThrs, equals(1));

      // THERMAL & DISPLAY
      expect(config.chargeThermal.bypassChargeThrottle, isTrue);
      expect(config.chargeThermal.hardwareChargeBypass, isTrue);
      expect(config.chargeThermal.gentleChargeMa, equals(500));
      expect(config.chargeThermal.unlockFpsThermal, isTrue);
      expect(config.chargeThermal.disableThermalServices, isTrue);
      expect(config.chargeThermal.batteryTempLimit, equals(46));
      expect(config.chargeThermal.bypassMinBattPct, equals(25));
      expect(config.refreshRate, equals(120));

      // VM
      expect(config.vm.swappiness, equals(100));
      expect(config.vm.statInterval, equals(10));
      expect(config.vm.watermarkScaleFactor, equals(150));
      expect(config.vm.mglru, isTrue);
      expect(config.vm.mglruMinTtlMs, equals(1000));
      expect(config.vm.compactionProactiveness, equals(20));

      // TOUCH
      expect(config.touch.gameMode, isTrue);
      expect(config.touch.thpSmooth, isTrue);
      expect(config.touch.touchDownThreshold, equals(10));
      expect(config.touch.touchMoveThreshold, equals(20));
    });

    test('round-trip serialization preserves all values', () {
      final config = ProfileConfParser.parse(sampleProfileConf);
      final serialized = ProfileConfParser.serialize(ProfileType.balanced, config);
      final reloaded = ProfileConfParser.parse(serialized);

      expect(reloaded.cpu.governors, equals(config.cpu.governors));
      expect(reloaded.cpu.maxFreqs, equals(config.cpu.maxFreqs));
      expect(reloaded.cpu.minFreqs, equals(config.cpu.minFreqs));
      expect(reloaded.uclamp.uclampMinTopApp, equals(config.uclamp.uclampMinTopApp));
      expect(reloaded.gpu.gpuFreq, equals(config.gpu.gpuFreq));
      expect(reloaded.gpu.gpuMinFreq, equals(config.gpu.gpuMinFreq));
      expect(reloaded.gpu.gpuMaxFreq, equals(config.gpu.gpuMaxFreq));
      expect(reloaded.gpu.gpuGovernor, equals(config.gpu.gpuGovernor));
      expect(reloaded.gpu.gedSmartBoost, equals(config.gpu.gedSmartBoost));
      expect(reloaded.gpu.gedBoostEnable, equals(config.gpu.gedBoostEnable));
      expect(reloaded.fpsgo.forceOnOff, equals(config.fpsgo.forceOnOff));
      expect(reloaded.fpsgo.rescueEnable, equals(config.fpsgo.rescueEnable));
      expect(reloaded.fpsgo.ultraRescue, equals(config.fpsgo.ultraRescue));
      expect(reloaded.fpsgo.cpumaskHeavy, equals(config.fpsgo.cpumaskHeavy));
      expect(reloaded.gbe.gbeThrmHdrm, equals(config.gbe.gbeThrmHdrm));
      expect(reloaded.gbe.magtCurrentAvg, equals(config.gbe.magtCurrentAvg));
      expect(reloaded.gbe.magtCurrentMax, equals(config.gbe.magtCurrentMax));
      expect(reloaded.gbe.magtFpsdropThrs, equals(config.gbe.magtFpsdropThrs));
      expect(reloaded.chargeThermal.batteryTempLimit, equals(config.chargeThermal.batteryTempLimit));
      expect(reloaded.chargeThermal.gentleChargeMa, equals(config.chargeThermal.gentleChargeMa));
      expect(reloaded.chargeThermal.disableThermalServices, equals(config.chargeThermal.disableThermalServices));
      expect(reloaded.refreshRate, equals(config.refreshRate));
      expect(serialized.contains('[THERMAL_GUARDIAN]'), isFalse);
      expect(reloaded.vm.swappiness, equals(config.vm.swappiness));
      expect(reloaded.vm.mglruMinTtlMs, equals(config.vm.mglruMinTtlMs));
      expect(reloaded.touch.gameMode, equals(config.touch.gameMode));
      expect(reloaded.touch.thpSmooth, equals(config.touch.thpSmooth));
      expect(reloaded.touch.touchDownThreshold, equals(config.touch.touchDownThreshold));
      expect(reloaded.touch.touchMoveThreshold, equals(config.touch.touchMoveThreshold));
    });

    test('handles DVFS sentinel (-1) correctly for gpufreqv2', () {
      const dvfsConf = '''
[GPU]
GPU_FREQ=-1
GPU_MIN_FREQ=650000
GPU_MAX_FREQ=1400000
GPU_GOVERNOR="simple_ondemand"
''';
      final config = ProfileConfParser.parse(dvfsConf, gpuType: 'gpufreqv2');
      expect(config.gpu.gpuFreq, equals(-1));
      expect(config.gpu.gpuMinFreq, equals(650000));
      expect(config.gpu.gpuMaxFreq, equals(1400000));
      expect(config.gpu.gpuGovernor, equals('simple_ondemand'));

      final serialized = ProfileConfParser.serialize(
        ProfileType.performance,
        config,
        gpuType: 'gpufreqv2',
      );
      expect(serialized.contains('GPU_FREQ=-1'), isTrue);
      expect(serialized.contains('GPU_MIN_FREQ=650000'), isTrue);
      expect(serialized.contains('GPU_MAX_FREQ=1400000'), isTrue);
      expect(serialized.contains('GPU_GOVERNOR="simple_ondemand"'), isTrue);
    });

    test('handles legacy gpufreq correctly (DVFS 0 sentinel, no min/max)', () {
      const legacyConf = '''
[GPU]
GPU_FREQ=0
GPU_GOVERNOR="none"
''';
      final config = ProfileConfParser.parse(legacyConf, gpuType: 'gpufreq');
      // In-memory representation should normalize DVFS to -1
      expect(config.gpu.gpuFreq, equals(-1));
      expect(config.gpu.gpuMinFreq, isNull);
      expect(config.gpu.gpuMaxFreq, isNull);

      final serialized = ProfileConfParser.serialize(
        ProfileType.performance,
        config.copyWith(
          gpu: config.gpu.copyWith(
            gpuMinFreq: 500000, // Even if set in memory, must NOT serialize on legacy
            gpuMaxFreq: 800000,
          ),
        ),
        gpuType: 'gpufreq',
      );
      // Must serialize GPU_FREQ=0 for legacy DVFS
      expect(serialized.contains('GPU_FREQ=0'), isTrue);
      expect(serialized.contains('GPU_FREQ=-1'), isFalse);
      // Must always force GPU_GOVERNOR="none" on legacy gpufreq
      expect(serialized.contains('GPU_GOVERNOR="none"'), isTrue);
      // Must NOT contain GPU_MIN_FREQ or GPU_MAX_FREQ
      expect(serialized.contains('GPU_MIN_FREQ'), isFalse);
      expect(serialized.contains('GPU_MAX_FREQ'), isFalse);
    });

    test('preserves v17.3 daemon-only keys inside known sections on round-trip', () {
      const v173PerfConf = '''
[CPU]
GOVERNOR="sugov_ext sugov_ext sugov_ext"
UP_RATE_LIMIT_US="500 500 500"
DOWN_RATE_LIMIT_US="10000 16000 20000"
CORE_CONFIG="cpu0:4:4|cpu4:3:3|cpu7:1:1"
MAX_FREQS="2200000 3200000 3350000"
MIN_FREQS="800000 1100000 1200000"
SCHED_ENERGY_AWARE=1
CPU_DMA_LATENCY_US=100
TASK_TURBO_FEATS=15
METIS_PERF_MODE=0

[DVFSRC]
TURBO_QOS=0
REQ_DDR_OPP=-1
FORCE_VCORE_OPP=255

[UFS]
UFS_GOVERNOR="performance"
UFS_CLK_ENABLE=0
CLKGATE_DELAY_MS=50
CLKGATE_ENABLE=0
WRITE_BOOSTER=1

[FPSGO]
FORCE_ONOFF=1
BOOST_TA=0
FSTB_TUNE_QUANTILE=95
BLC_BOOST=3
BOOST_VIP=1
BYPASS_NON_SF=1
RESCUE_ENABLE=-1
ULTRA_RESCUE=-1
CPUMASK_HEAVY=240

[VM]
SWAPPINESS=25
STAT_INTERVAL=15
WATERMARK_SCALE_FACTOR=35
MGLRU=true
MGLRU_MIN_TTL_MS=0
COMPACTION_PROACTIVENESS=0
VFS_CACHE_PRESSURE=50

[TOUCH]
GAME_MODE=true
THP_SMOOTH=false
TOUCH_DOWN_THRESHOLD=0
TOUCH_MOVE_THRESHOLD=0
SENSOR_BOOST=true
''';

      final config = ProfileConfParser.parse(v173PerfConf);
      final serialized = ProfileConfParser.serialize(ProfileType.performance, config);

      expect(config.ufs.clkgateDelayMs, equals(50));
      expect(config.ufs.clkgateEnable, equals(0));
      expect(config.ufs.writeBooster, equals(1));
      expect(config.vm.vfsCachePressure, equals(50));
      expect(config.vm.mglruMinTtlMs, equals(0));
      expect(config.touch.sensorBoost, isTrue);
      expect(serialized, contains('CPU_DMA_LATENCY_US=100'));
      expect(serialized, contains('TASK_TURBO_FEATS=15'));
      expect(serialized, contains('METIS_PERF_MODE=0'));
      expect(serialized, contains('FORCE_VCORE_OPP=255'));
      expect(serialized, contains('CLKGATE_DELAY_MS=50'));
      expect(serialized, contains('CLKGATE_ENABLE=0'));
      expect(serialized, contains('WRITE_BOOSTER=1'));
      expect(serialized, contains('BLC_BOOST=3'));
      expect(serialized, isNot(contains('BLC_BOOST=1')));
      expect(serialized, contains('BOOST_VIP=1'));
      expect(serialized, contains('RESCUE_ENABLE=-1'));
      expect(serialized, contains('ULTRA_RESCUE=-1'));
      expect(serialized, contains('MGLRU_MIN_TTL_MS=0'));
      expect(serialized, contains('COMPACTION_PROACTIVENESS=0'));
      expect(serialized, contains('VFS_CACHE_PRESSURE=50'));
      expect(serialized, contains('SENSOR_BOOST=true'));
    });

    test('parses MGLRU_ENABLED=false and 0 without forcing true', () {
      const confFalse = '''
[VM]
MGLRU_ENABLED=false
''';
      const confZero = '''
[VM]
MGLRU_ENABLED=0
''';
      expect(ProfileConfParser.parse(confFalse).vm.mglru, isFalse);
      expect(ProfileConfParser.parse(confZero).vm.mglru, isFalse);
    });

    test('preserves COMPACT_ON_LAUNCH and zero rate limits on round-trip', () {
      const conf = '''
[CPU]
UP_RATE_LIMIT_US="0 0 0"
DOWN_RATE_LIMIT_US="0 0 0"

[VM]
SWAPPINESS=25
COMPACT_ON_LAUNCH=1
''';
      final parsed = ProfileConfParser.parse(conf);
      expect(parsed.cpu.upRateLimitUs, equals([0, 0, 0]));
      expect(parsed.cpu.downRateLimitUs, equals([0, 0, 0]));

      final serialized = ProfileConfParser.serialize(ProfileType.balanced, parsed);
      expect(serialized, contains('UP_RATE_LIMIT_US="0 0 0"'));
      expect(serialized, contains('DOWN_RATE_LIMIT_US="0 0 0"'));
      expect(serialized, contains('COMPACT_ON_LAUNCH=1'));
    });

    test('handles malformed quotes, duplicate sections, and out-of-range values', () {
      const weirdConf = '''
[]
ORPHAN_KEY=123
[CPU]
GOVERNOR="schedutil
MIN_FREQS=
[CPU]
MAX_FREQS="2000000 3000000"
[THERMAL_CHARGE]
BATTERY_TEMP_LIMIT=999
BATTERY_CARE_LIMIT=10
BYPASS_MIN_BATT_PCT=200
[DISPLAY]
REFRESH_RATE=999
[VM]
SWAPPINESS=9999
''';
      final parsed = ProfileConfParser.parse(weirdConf);
      expect(parsed.cpu.governors, equals(['"schedutil']));
      expect(parsed.cpu.maxFreqs, equals([2000000, 3000000]));
      expect(parsed.chargeThermal.batteryTempLimit, equals(60));
      expect(parsed.chargeThermal.batteryCareLimit, equals(50));
      expect(parsed.chargeThermal.bypassMinBattPct, equals(95));
      expect(parsed.refreshRate, equals(240));
      expect(parsed.vm.swappiness, equals(200));
    });

    test('promotes schema version and NextGen daemon keys to first-class fields', () {
      const schemaV2Conf = '''
# PERFORMANCE Profile Configuration
CONFIG_SCHEMA_VERSION=2

[CPU]
GOVERNOR="sugov_ext"
CPU_DMA_LATENCY_US=50
TASK_TURBO_FEATS=7
METIS_PERF_MODE=1
CUSTOM_CPU_KEY=keepme

[UCLAMP]
UCLAMP_MIN_TOP_APP=17
UCLAMP_MAX_TOP_APP=100
UCLAMP_MIN_FG=5
UCLAMP_MAX_FG=80
UCLAMP_MIN_TOP_APP_U1024=174
UCLAMP_MAX_TOP_APP_U1024=1024
UCLAMP_MIN_FG_U1024=51
UCLAMP_MAX_FG_U1024=819

[DVFSRC]
FORCE_VCORE_OPP=3

[FPSGO]
FORCE_ONOFF=1
BOOST_TA=0
FSTB_TUNE_QUANTILE=50
BLC_BOOST=2
BYPASS_NON_SF=0
''';

      final parsed = ProfileConfParser.parse(schemaV2Conf);
      expect(parsed.configSchemaVersion, equals(2));
      expect(parsed.cpu.cpuDmaLatencyUs, equals(50));
      expect(parsed.cpu.taskTurboFeats, equals(7));
      expect(parsed.cpu.metisPerfMode, equals(1));
      expect(parsed.uclamp.uclampMinTopAppU1024, equals(174));
      expect(parsed.uclamp.uclampMaxTopAppU1024, equals(1024));
      expect(parsed.uclamp.uclampMinFgU1024, equals(51));
      expect(parsed.uclamp.uclampMaxFgU1024, equals(819));
      expect(parsed.devfreq.forceVcoreOpp, equals(3));
      expect(parsed.fpsgo.blcBoost, equals(2));
      expect(parsed.fpsgo.bypassNonSf, equals(0));

      // Promoted keys must not leak into extraSectionKeys; unknown keys must remain.
      expect(parsed.extraSectionKeys['CPU'], equals({'CUSTOM_CPU_KEY': 'keepme'}));
      expect(parsed.extraSectionKeys['UCLAMP'], isNull);
      expect(parsed.extraSectionKeys['DVFSRC'], isNull);
      expect(parsed.extraSectionKeys['FPSGO'], isNull);

      final serialized = ProfileConfParser.serialize(ProfileType.performance, parsed);
      expect(serialized, contains('CONFIG_SCHEMA_VERSION=2'));
      expect(serialized, contains('CPU_DMA_LATENCY_US=50'));
      expect(serialized, contains('TASK_TURBO_FEATS=7'));
      expect(serialized, contains('METIS_PERF_MODE=1'));
      expect(serialized, contains('CUSTOM_CPU_KEY=keepme'));
      expect(serialized, contains('UCLAMP_MIN_TOP_APP_U1024=174'));
      expect(serialized, contains('UCLAMP_MAX_TOP_APP_U1024=1024'));
      expect(serialized, contains('UCLAMP_MIN_FG_U1024=51'));
      expect(serialized, contains('UCLAMP_MAX_FG_U1024=819'));
      expect(serialized, contains('[DVFSRC]'));
      expect(serialized, contains('FORCE_VCORE_OPP=3'));
      expect(serialized, isNot(contains('TURBO_QOS=')));
      expect(serialized, contains('BLC_BOOST=2'));
      expect(serialized, contains('BYPASS_NON_SF=0'));

      final reloaded = ProfileConfParser.parse(serialized);
      expect(reloaded.configSchemaVersion, equals(2));
      expect(reloaded.cpu.cpuDmaLatencyUs, equals(50));
      expect(reloaded.cpu.taskTurboFeats, equals(7));
      expect(reloaded.cpu.metisPerfMode, equals(1));
      expect(reloaded.uclamp.uclampMinTopAppU1024, equals(174));
      expect(reloaded.uclamp.uclampMaxTopAppU1024, equals(1024));
      expect(reloaded.uclamp.uclampMinFgU1024, equals(51));
      expect(reloaded.uclamp.uclampMaxFgU1024, equals(819));
      expect(reloaded.devfreq.forceVcoreOpp, equals(3));
      expect(reloaded.fpsgo.blcBoost, equals(2));
      expect(reloaded.fpsgo.bypassNonSf, equals(0));
      expect(reloaded.extraSectionKeys['CPU'], equals({'CUSTOM_CPU_KEY': 'keepme'}));
    });

    test('remains backward compatible with minimal legacy conf files', () {
      const legacyMinimal = '''
[CPU]
GOVERNOR="schedutil"

[FPSGO]
FORCE_ONOFF=2
BOOST_TA=0
FSTB_TUNE_QUANTILE=50
''';
      final parsed = ProfileConfParser.parse(legacyMinimal);
      expect(parsed.configSchemaVersion, isNull);
      expect(parsed.cpu.cpuDmaLatencyUs, isNull);
      expect(parsed.cpu.taskTurboFeats, isNull);
      expect(parsed.cpu.metisPerfMode, isNull);
      expect(parsed.uclamp.uclampMinTopAppU1024, isNull);
      expect(parsed.uclamp.uclampMaxTopAppU1024, isNull);
      expect(parsed.uclamp.uclampMinFgU1024, isNull);
      expect(parsed.uclamp.uclampMaxFgU1024, isNull);
      expect(parsed.devfreq.forceVcoreOpp, isNull);
      expect(parsed.fpsgo.blcBoost, isNull);
      expect(parsed.fpsgo.bypassNonSf, isNull);

      final serialized = ProfileConfParser.serialize(ProfileType.balanced, parsed);
      expect(serialized, isNot(contains('CONFIG_SCHEMA_VERSION=')));
      expect(serialized, isNot(contains('CPU_DMA_LATENCY_US=')));
      expect(serialized, isNot(contains('TASK_TURBO_FEATS=')));
      expect(serialized, isNot(contains('METIS_PERF_MODE=')));
      expect(serialized, isNot(contains('UCLAMP_MIN_TOP_APP_U1024=')));
      expect(serialized, isNot(contains('FORCE_VCORE_OPP=')));
      expect(serialized, isNot(contains('BLC_BOOST=')));
      expect(serialized, isNot(contains('BYPASS_NON_SF=')));
    });

    test('ignores CONFIG_SCHEMA_VERSION after empty section header', () {
      const malformed = '''
[]
CONFIG_SCHEMA_VERSION=9
[CPU]
GOVERNOR="schedutil"
''';
      final parsed = ProfileConfParser.parse(malformed);
      expect(parsed.configSchemaVersion, isNull);
    });

    test('parses and serializes GED_KPI_ENABLE from [GPU] and [GED] sections', () {
      const gpuOn = '''
[GPU]
GPU_FREQ=-1
GPU_GOVERNOR="simple_ondemand"
GED_KPI_ENABLE=1
''';
      final parsedOn = ProfileConfParser.parse(gpuOn);
      expect(parsedOn.gpu.gedKpiEnable, equals(1));
      final serOn = ProfileConfParser.serialize(ProfileType.performance, parsedOn);
      expect(serOn, contains('GED_KPI_ENABLE=1'));

      const gpuOff = '''
[GPU]
GPU_FREQ=-1
GED_KPI_ENABLE=0
''';
      final parsedOff = ProfileConfParser.parse(gpuOff);
      expect(parsedOff.gpu.gedKpiEnable, equals(0));
      final serOff = ProfileConfParser.serialize(ProfileType.balanced, parsedOff);
      expect(serOff, contains('GED_KPI_ENABLE=0'));

      const gpuAuto = '''
[GPU]
GPU_FREQ=-1
GED_KPI_ENABLE=-1
''';
      final parsedAuto = ProfileConfParser.parse(gpuAuto);
      expect(parsedAuto.gpu.gedKpiEnable, equals(-1));
      final serAuto = ProfileConfParser.serialize(ProfileType.balanced, parsedAuto);
      expect(serAuto, isNot(contains('GED_KPI_ENABLE=')));

      const gedFallback = '''
[GPU]
GPU_FREQ=-1

[GED]
GED_KPI_ENABLE=1
OTHER_GED_KEY=42
''';
      final parsedGed = ProfileConfParser.parse(gedFallback);
      expect(parsedGed.gpu.gedKpiEnable, equals(1));
      final serGed = ProfileConfParser.serialize(ProfileType.performance, parsedGed);
      expect(serGed, contains('GED_KPI_ENABLE=1'));
      expect(serGed, contains('OTHER_GED_KEY=42'));
      expect(RegExp(r'GED_KPI_ENABLE=').allMatches(serGed).length, equals(1));

      const gedOnly = '''
[GPU]
GPU_FREQ=-1

[GED]
GED_KPI_ENABLE=0
''';
      final parsedGedOnly = ProfileConfParser.parse(gedOnly);
      expect(parsedGedOnly.gpu.gedKpiEnable, equals(0));
      final serGedOnly = ProfileConfParser.serialize(ProfileType.powersave, parsedGedOnly);
      expect(serGedOnly, contains('GED_KPI_ENABLE=0'));
      expect(serGedOnly, isNot(contains('[GED]')));
    });
  });
}
