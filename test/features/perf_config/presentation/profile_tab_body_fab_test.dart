import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/perf_config/data/profile_config.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/perf_config/presentation/widgets/profile_save_fab.dart';
import 'package:manager/features/perf_config/presentation/widgets/profile_tab_body.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

ProfileConfig _sampleProfileConfig() => const ProfileConfig(
  cpu: CpuConfig(
    governors: ['schedutil'],
    downRateLimitUs: [5000],
    upRateLimitUs: [500],
    coreConfig: [CoreClusterConfig(cpuId: 'cpu0', totalCores: 4, onlineCores: 4)],
    maxFreqs: [2000000],
    minFreqs: [400000],
  ),
  gpu: GpuConfig(gpuFreq: -1, gpuGovernor: 'none'),
  devfreq: DevfreqConfig(dvfGovernor: 'simple_ondemand'),
  ufs: UfsConfig(ufsGovernor: 'simple_ondemand', ufsClkEnable: 1),
  fpsgo: FpsgoConfig(forceOnOff: 2, boostTa: 1),
);

DeviceConfig _sampleDeviceConfig() => const DeviceConfig(
  socName: 'mt6897',
  archType: '4+3+1',
  gpuType: 'gpufreqv2',
  totalPolicies: 1,
  policies: [
    CpuPolicy(
      index: 0,
      path: '/sys/devices/system/cpu/cpufreq/policy0',
      cpus: [0, 1, 2, 3],
      freqs: [2000000, 400000],
      governors: ['schedutil'],
      maxFreq: 2000000,
      minFreq: 400000,
    ),
  ],
  gpuFreqs: [],
  gpuGovernors: ['none'],
  dvfFreqs: [],
  dvfGovernors: [],
  dvfAvailable: false,
  ufsFreqs: [],
  ufsGovernors: [],
  ufsAvailable: false,
);

Widget _buildHarness({required EdgeInsets viewInsets}) {
  final sampleProfile = _sampleProfileConfig();
  final sampleDevice = _sampleDeviceConfig();

  return ProviderScope(
    overrides: [
      deviceConfigProvider.overrideWith((ref) async => sampleDevice),
      profileConfigProvider(ProfileType.balanced)
          .overrideWith((ref) async => sampleProfile),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(400, 800),
          viewInsets: viewInsets,
        ),
        child: const Scaffold(
          extendBody: true,
          bottomNavigationBar: SizedBox(height: 96),
          body: Scaffold(
            body: ProfileTabBody(profile: ProfileType.balanced),
          ),
        ),
      ),
    ),
  );
}

Future<void> _markEditorDirty(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final element = tester.element(find.byType(ProfileTabBody));
  final container = ProviderScope.containerOf(element);
  final current = container.read(profileEditorProvider(ProfileType.balanced)).config!;
  container
      .read(profileEditorProvider(ProfileType.balanced).notifier)
      .update(current.copyWith(refreshRate: 120));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'positions save/revert FAB above the floating nav bar when keyboard is closed',
    (tester) async {
      await tester.pumpWidget(_buildHarness(viewInsets: EdgeInsets.zero));
      await _markEditorDirty(tester);

      final positioned = tester.widget<AnimatedPositioned>(
        find.ancestor(
          of: find.byType(ProfileSaveFab),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      expect(positioned.bottom, 96.0 + AppConstants.spacing16);
    },
  );

  testWidgets(
    'repositions save/revert FAB just above the keyboard when keyboard is open',
    (tester) async {
      await tester.pumpWidget(
        _buildHarness(viewInsets: const EdgeInsets.only(bottom: 300)),
      );
      await _markEditorDirty(tester);

      final positioned = tester.widget<AnimatedPositioned>(
        find.ancestor(
          of: find.byType(ProfileSaveFab),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      expect(positioned.bottom, AppConstants.spacing16);
    },
  );
}
