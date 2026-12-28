import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/perf_config/presentation/widgets/devfreq_card.dart';
import 'package:manager/features/perf_config/presentation/widgets/freq_slider.dart';
import 'package:manager/features/perf_config/presentation/widgets/gpu_card.dart';
import 'package:manager/features/profiles/presentation/widgets/hardware_telemetry_card.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/l10n/l10n.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: ThemeData.dark().copyWith(
      extensions: const [PerfColors.dark],
    ),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

DeviceConfig _makeDeviceConfig({
  String socName = 'mt6785',
  int minDramFreq = 0,
  int maxDramFreq = 0,
  int minGpuFreqKhz = 0,
  int maxGpuFreqKhz = 0,
}) {
  return DeviceConfig(
    socName: socName,
    archType: '6+2',
    gpuType: 'gpufreq',
    totalPolicies: 2,
    policies: const [
      CpuPolicy(
        index: 0,
        path: '/sys/devices/system/cpu/cpufreq/policy0',
        cpus: [0, 1, 2, 3, 4, 5],
        freqs: [2000000, 1500000, 500000],
        governors: ['schedutil'],
        maxFreq: 2000000,
        minFreq: 500000,
      ),
      CpuPolicy(
        index: 1,
        path: '/sys/devices/system/cpu/cpufreq/policy6',
        cpus: [6, 7],
        freqs: [2050000, 1600000, 774000],
        governors: ['schedutil'],
        maxFreq: 2050000,
        minFreq: 774000,
      ),
    ],
    gpuFreqs: const [800000, 500000, 299000],
    gpuGovernors: const ['none'],
    dvfFreqs: const [],
    dvfGovernors: const [],
    ufsFreqs: const [],
    ufsGovernors: const [],
    minDramFreq: minDramFreq,
    maxDramFreq: maxDramFreq,
    minGpuFreqKhz: minGpuFreqKhz,
    maxGpuFreqKhz: maxGpuFreqKhz,
  );
}

void main() {
  group('HardwareTelemetryCard', () {
    testWidgets(
      'normalizes MT6785 legacy DRAM kHz, hides fake 20% GPU gauge, and falls back header to SoC name',
      (tester) async {
        const state = SystemState(
          currentProfile: ProfileType.balanced,
          thermalState: ThermalState.enabled,
          socName: 'MT6785',
          socArch: '6+2',
          cpuClusters: 'P0: 1500MHz | P1: 1800MHz',
          gpuFreq: 'N/A',
          dramFreq: '4266000MHz',
          uclamp: 'Not supported',
        );

        await tester.pumpWidget(
          _wrapWithApp(
            HardwareTelemetryCard(
              state: state,
              deviceConfig: _makeDeviceConfig(
                minDramFreq: 800000,
                maxDramFreq: 4266000,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SILICON DIE · 6+2'), findsOneWidget);
        expect(find.text('MT6785'), findsOneWidget);
        expect(find.text('Not supported'), findsNothing);

        expect(find.text('4266 MHz'), findsOneWidget);
        expect(find.text('4266000MHz'), findsNothing);
        expect(find.text('100%'), findsOneWidget);

        expect(find.text('N/A'), findsOneWidget);
        expect(find.text('--'), findsOneWidget);
        expect(find.text('20%'), findsNothing);

        final arcGauge = tester.widget<ArcGauge>(find.byType(ArcGauge));
        expect(arcGauge.ratio, equals(0.0));
      },
    );

    testWidgets(
      'falls back die header to SoC name for N/A, none, and empty uclamp',
      (tester) async {
        for (final token in ['N/A', 'none', 'NOT SUPPORTED', '']) {
          final state = SystemState(
            currentProfile: ProfileType.balanced,
            thermalState: ThermalState.enabled,
            socName: 'mt6785',
            socArch: '6+2',
            uclamp: token,
          );

          await tester.pumpWidget(
            _wrapWithApp(HardwareTelemetryCard(state: state)),
          );
          await tester.pumpAndSettle();

          expect(find.text('MT6785'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'normalizes Hz-mislabeled DRAM and kHz/Hz-mislabeled GPU strings',
      (tester) async {
        const stateKhzGpu = SystemState(
          currentProfile: ProfileType.performance,
          thermalState: ThermalState.enabled,
          socName: 'mt6785',
          socArch: '6+2',
          gpuFreq: '800000MHz',
          dramFreq: '4266000000MHz',
          uclamp: 'Not supported',
        );

        await tester.pumpWidget(
          _wrapWithApp(
            HardwareTelemetryCard(
              state: stateKhzGpu,
              deviceConfig: _makeDeviceConfig(
                minDramFreq: 800000000,
                maxDramFreq: 4266000000,
                minGpuFreqKhz: 200000,
                maxGpuFreqKhz: 800000,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('4266 MHz'), findsOneWidget);
        expect(find.text('800 MHz'), findsOneWidget);
        expect(find.text('100%'), findsNWidgets(2));
        expect(tester.widget<ArcGauge>(find.byType(ArcGauge)).ratio, equals(1.0));

        const stateHzGpu = SystemState(
          currentProfile: ProfileType.performance,
          thermalState: ThermalState.enabled,
          socName: 'mt6785',
          socArch: '6+2',
          gpuFreq: '800000000MHz',
          dramFreq: '4266000MHz',
          uclamp: 'Not supported',
        );

        await tester.pumpWidget(
          _wrapWithApp(
            HardwareTelemetryCard(
              state: stateHzGpu,
              deviceConfig: _makeDeviceConfig(
                minDramFreq: 800000,
                maxDramFreq: 4266000,
                minGpuFreqKhz: 200000,
                maxGpuFreqKhz: 800000,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('800 MHz'), findsOneWidget);
        expect(find.text('4266 MHz'), findsOneWidget);
      },
    );

    testWidgets(
      'renders modern duchamp telemetry with uClamp 0–100%, GPU %, and 8533 MHz DRAM',
      (tester) async {
        const state = SystemState(
          currentProfile: ProfileType.performance,
          thermalState: ThermalState.enabled,
          socName: 'mt6897',
          socArch: '4+3+1',
          cpuClusters: 'P0: 2200MHz | P1: 3000MHz | P2: 3350MHz',
          gpuFreq: '1100MHz',
          dramFreq: '8533MHz',
          uclamp: 'min: 0 | max: max',
        );

        final duchampConfig = DeviceConfig(
          socName: 'mt6897',
          archType: '4+3+1',
          gpuType: 'gpufreqv2',
          totalPolicies: 3,
          policies: const [
            CpuPolicy(
              index: 0,
              path: '/sys/devices/system/cpu/cpufreq/policy0',
              cpus: [0, 1, 2, 3],
              freqs: [2200000, 480000],
              governors: ['sugov_ext'],
              maxFreq: 2200000,
              minFreq: 480000,
            ),
            CpuPolicy(
              index: 1,
              path: '/sys/devices/system/cpu/cpufreq/policy4',
              cpus: [4, 5, 6],
              freqs: [3200000, 400000],
              governors: ['sugov_ext'],
              maxFreq: 3200000,
              minFreq: 400000,
            ),
            CpuPolicy(
              index: 2,
              path: '/sys/devices/system/cpu/cpufreq/policy7',
              cpus: [7],
              freqs: [3350000, 400000],
              governors: ['sugov_ext'],
              maxFreq: 3350000,
              minFreq: 400000,
            ),
          ],
          gpuFreqs: const [1400000, 265000],
          gpuGovernors: const ['none'],
          dvfFreqs: const [800000000, 8533000000],
          dvfGovernors: const ['simple_ondemand'],
          ufsFreqs: const [],
          ufsGovernors: const [],
          minDramFreq: 800000000,
          maxDramFreq: 8533000000,
          minGpuFreqKhz: 265000,
          maxGpuFreqKhz: 1400000,
        );

        await tester.pumpWidget(
          _wrapWithApp(
            HardwareTelemetryCard(
              state: state,
              deviceConfig: duchampConfig,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('uClamp 0–100%'), findsOneWidget);
        expect(find.text('8533 MHz'), findsOneWidget);
        expect(find.text('1100 MHz'), findsOneWidget);
        // (1100 - 265) / (1400 - 265) = 0.7357 -> 74%
        expect(find.text('74%'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('--'), findsNothing);
        expect(
          tester.widget<ArcGauge>(find.byType(ArcGauge)).ratio,
          closeTo((1100 - 265) / (1400 - 265), 0.001),
        );
      },
    );

    testWidgets(
      'DRAM N/A displays -- (not 25%) with empty progress track',
      (tester) async {
        const state = SystemState(
          currentProfile: ProfileType.balanced,
          thermalState: ThermalState.enabled,
          socName: 'mt6785',
          gpuFreq: 'N/A',
          dramFreq: 'N/A',
          uclamp: 'Not supported',
        );

        await tester.pumpWidget(
          _wrapWithApp(HardwareTelemetryCard(state: state)),
        );
        await tester.pumpAndSettle();

        expect(find.text('--'), findsNWidgets(2));
        expect(find.text('20%'), findsNothing);
        expect(find.text('25%'), findsNothing);

        final bar = tester.widget<FractionallySizedBox>(
          find.byType(FractionallySizedBox),
        );
        expect(bar.widthFactor, equals(0.0));
      },
    );

    testWidgets(
      'computes accurate DRAM ratio for deviceConfig bounds in Hz, kHz, and MHz',
      (tester) async {
        const state = SystemState(
          currentProfile: ProfileType.balanced,
          thermalState: ThermalState.enabled,
          socName: 'mt6785',
          gpuFreq: 'N/A',
          dramFreq: '2533MHz',
        );

        final boundsCases = <(int, int, String)>[
          (800000000, 4266000000, 'Hz'),
          (800000, 4266000, 'kHz'),
          (800, 4266, 'MHz'),
        ];

        for (final (minFreq, maxFreq, label) in boundsCases) {
          await tester.pumpWidget(
            _wrapWithApp(
              HardwareTelemetryCard(
                state: state,
                deviceConfig: _makeDeviceConfig(
                  minDramFreq: minFreq,
                  maxDramFreq: maxFreq,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // (2533 - 800) / (4266 - 800) = 1733 / 3466 = 0.5 -> 50%
          expect(
            find.text('50%'),
            findsOneWidget,
            reason: 'Expected 50% for DRAM bounds in $label',
          );
        }
      },
    );
  });

  group('formatFreq and FreqSlider unit handling', () {
    test('formats Hz, kHz, and MHz accurately including low UFS Hz', () {
      // UFS low Hz must NOT be misclassified as kHz
      expect(formatFreq(19200000, isKHz: false), equals('19.2 MHz'));
      expect(formatFreq(19200000, unit: FreqUnit.hz), equals('19.2 MHz'));
      expect(formatFreq(458333313, isKHz: false), equals('458 MHz'));
      expect(formatFreq(273000000, isKHz: false), equals('273 MHz'));

      // DRAM Hz / kHz / MHz
      expect(formatFreq(4266000000, isKHz: false), equals('4.3 GHz'));
      expect(formatFreq(4266000, unit: FreqUnit.khz), equals('4.3 GHz'));
      expect(formatFreq(4266, unit: FreqUnit.mhz), equals('4.3 GHz'));
      expect(formatFreq(800000, unit: FreqUnit.khz), equals('800 MHz'));

      // CPU / GPU kHz
      expect(formatFreq(2000000, isKHz: true), equals('2 GHz'));
      expect(formatFreq(1400000, isKHz: true), equals('1.4 GHz'));
      expect(formatFreq(800000, isKHz: true), equals('800 MHz'));
      expect(formatFreq(480000, isKHz: true), equals('480 MHz'));
    });

    testWidgets('DevfreqCard renders legacy kHz DRAM frequencies correctly', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          DevfreqCard(
            dvfGovernor: 'simple_ondemand',
            currentMinFreq: 800000,
            currentMaxFreq: 4266000,
            availableFreqs: const [800000, 1600000, 3200000, 4266000],
            availableGovernors: const ['simple_ondemand', 'performance'],
            color: Colors.teal,
            onChanged: ({governor, minFreq, maxFreq, turboQos}) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('800 MHz'), findsOneWidget);
      expect(find.text('4.3 GHz'), findsOneWidget);
      expect(find.text('4 MHz'), findsNothing);
    });

    testWidgets('GpuCard renders both kHz and raw Hz frequencies accurately', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          GpuCard(
            gpuFreq: 800000,
            gpuGovernor: 'none',
            availableFreqs: const [800000, 500000, 299000],
            availableGovernors: const ['none'],
            hasGovernor: false,
            supportsMinMaxFreq: false,
            color: Colors.teal,
            onChanged: ({freq, governor, minFreq, maxFreq, gedKpiEnable}) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('800 MHz'), findsOneWidget);
      expect(find.text('| 299 MHz'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithApp(
          GpuCard(
            gpuFreq: 800000000,
            gpuGovernor: 'none',
            availableFreqs: const [800000000, 500000000, 299000000],
            availableGovernors: const ['none'],
            hasGovernor: false,
            supportsMinMaxFreq: false,
            color: Colors.teal,
            onChanged: ({freq, governor, minFreq, maxFreq, gedKpiEnable}) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('800 MHz'), findsOneWidget);
      expect(find.text('| 299 MHz'), findsOneWidget);
      expect(find.text('800 GHz'), findsNothing);
    });
  });
}
