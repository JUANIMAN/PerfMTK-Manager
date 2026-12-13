import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/core/providers/app_services_providers.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/data/app_native_service.dart';
import 'package:manager/features/app_profiles/data/config_repository.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/features/app_profiles/presentation/config_repository_provider.dart';
import 'package:manager/features/app_profiles/presentation/widgets/directives_draft.dart';
import 'package:manager/features/system/data/models/profile.dart';

class _FakeConfigRepository implements ConfigRepository {
  ConfigData _data;
  Map<String, AppProfileEntryData>? lastSavedEntries;

  _FakeConfigRepository(this._data);

  @override
  Future<bool> configExists() async => _data.existsOnDisk;

  @override
  Future<ConfigData> loadConfig() async => _data;

  @override
  Future<void> saveConfig(
    Map<String, AppProfileEntryData> entries,
    ProfileType defaultProfile,
    ProfileType screenOffProfile,
    int appDebounceMs,
  ) async {
    lastSavedEntries = Map<String, AppProfileEntryData>.from(entries);
    _data = ConfigData(
      entries: Map<String, AppProfileEntryData>.from(entries),
      defaultProfile: defaultProfile,
      screenOffProfile: screenOffProfile,
      appDebounceMs: appDebounceMs,
      existsOnDisk: true,
    );
  }

  @override
  Future<bool> updateDefaultProfile(ProfileType profile) async => true;

  @override
  Future<void> deleteConfig() async {
    _data = ConfigData.empty();
  }
}

class _FakeAppNativeService implements AppNativeService {
  final List<AppInfo> _apps;

  const _FakeAppNativeService(this._apps);

  @override
  Future<List<AppInfo>> getInstalledApps({bool excludeSystemApps = true}) async =>
      excludeSystemApps
          ? _apps.where((app) => !app.isSystemApp).toList()
          : _apps;

  @override
  Future<List<AppInfo>> loadInstalledApps({required bool includeSystemApps}) async =>
      includeSystemApps
          ? _apps
          : _apps.where((app) => !app.isSystemApp).toList();
}

void main() {
  const pkg = 'com.example.game';
  const sysPkg = 'com.android.systemui';

  AppInfo makeApp({
    String name = 'Example Game',
    String packageName = pkg,
    bool isSystemApp = false,
  }) => AppInfo.create({
    'name': name,
    'package_name': packageName,
    'is_system_app': isSystemApp,
  });

  ProviderContainer makeContainer(
    _FakeConfigRepository repo, {
    List<AppInfo>? apps,
  }) {
    return ProviderContainer(
      overrides: [
        configRepositoryProvider.overrideWithValue(repo),
        appNativeServiceProvider.overrideWithValue(
          _FakeAppNativeService(apps ?? [makeApp()]),
        ),
      ],
    );
  }

  test(
    'DirectivesDraft clear removes editable overrides while preserving hidden ones',
    () {
      const base = AppDirectives(
        gbe: 1,
        fps: 120,
        renderBoost: 1,
        disableThermal: true,
        gentleCharge: 1000,
        dramMin: 5500000000,
        extraDirectives: ['custom_flag=1'],
      );

      final draft = DirectivesDraft.from(base)..clear();
      final result = draft.toDirectives(base: base);

      expect(draft.activeCount, 0);
      expect(result.gbe, isNull);
      expect(result.fps, isNull);
      expect(result.renderBoost, isNull);
      expect(result.disableThermal, isNull);
      expect(result.gentleCharge, isNull);
      expect(result.dramMin, 5500000000);
      expect(result.extraDirectives, ['custom_flag=1']);
    },
  );

  test(
    'setAppProfile with replaceDirectives clears existing directives in state and repo',
    () async {
      final repo = _FakeConfigRepository(
        const ConfigData(
          entries: {
            pkg: AppProfileEntryData(
              profile: ProfileType.performance,
              directives: AppDirectives(gbe: 1, fps: 120),
            ),
          },
          defaultProfile: ProfileType.balanced,
          screenOffProfile: ProfileType.powersave,
          appDebounceMs: 2000,
          existsOnDisk: true,
        ),
      );
      final container = makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(appProfileProvider.future);
      await container
          .read(appProfileProvider.notifier)
          .setAppProfile(
            pkg,
            ProfileType.performance,
            directives: null,
            replaceDirectives: true,
          );

      final state = container.read(appProfileProvider).requireValue;
      final app = state.appProfiles.single;
      expect(app.assignedProfile, ProfileType.performance);
      expect(app.directives, isNull);
      expect(repo.lastSavedEntries?[pkg]?.directives.isEmpty, isTrue);
    },
  );

  test(
    'setAppProfile without replaceDirectives preserves existing directives',
    () async {
      final repo = _FakeConfigRepository(
        const ConfigData(
          entries: {
            pkg: AppProfileEntryData(
              profile: ProfileType.performance,
              directives: AppDirectives(gbe: 1, fps: 90),
            ),
          },
          defaultProfile: ProfileType.balanced,
          screenOffProfile: ProfileType.powersave,
          appDebounceMs: 2000,
          existsOnDisk: true,
        ),
      );
      final container = makeContainer(repo);
      addTearDown(container.dispose);

      await container.read(appProfileProvider.future);
      await container
          .read(appProfileProvider.notifier)
          .setAppProfile(pkg, ProfileType.balanced);

      final state = container.read(appProfileProvider).requireValue;
      final app = state.appProfiles.single;
      expect(app.assignedProfile, ProfileType.balanced);
      expect(app.directives?.gbe, 1);
      expect(app.directives?.fps, 90);
      expect(repo.lastSavedEntries?[pkg]?.directives.fps, 90);
    },
  );

  test(
    'configuring a user app with includeSystemApps disabled preserves configured system apps',
    () async {
      final repo = _FakeConfigRepository(
        const ConfigData(
          entries: {},
          defaultProfile: ProfileType.balanced,
          screenOffProfile: ProfileType.powersave,
          appDebounceMs: 2000,
          existsOnDisk: true,
        ),
      );
      final apps = [
        makeApp(name: 'User App', packageName: pkg, isSystemApp: false),
        makeApp(name: 'System UI', packageName: sysPkg, isSystemApp: true),
      ];
      final container = makeContainer(repo, apps: apps);
      addTearDown(container.dispose);

      final notifier = container.read(appProfileProvider.notifier);
      await container.read(appProfileProvider.future);

      // 1. Enable system apps and configure a system app.
      await notifier.toggleSystemApps(true);
      await notifier.setAppProfile(
        sysPkg,
        ProfileType.performance,
        directives: const AppDirectives(fps: 120),
        replaceDirectives: true,
      );

      // 2. Disable system apps and configure a user app.
      await notifier.toggleSystemApps(false);
      await notifier.setAppProfile(
        pkg,
        ProfileType.powersave,
        replaceDirectives: true,
      );

      // Both entries must exist in persisted config.
      expect(repo.lastSavedEntries?[sysPkg]?.profile, ProfileType.performance);
      expect(repo.lastSavedEntries?[sysPkg]?.directives.fps, 120);
      expect(repo.lastSavedEntries?[pkg]?.profile, ProfileType.powersave);

      // 3. Re-enable system apps and verify both appear configured in state.
      await notifier.toggleSystemApps(true);
      final state = container.read(appProfileProvider).requireValue;
      final sysApp = state.appProfiles.firstWhere(
        (a) => a.appInfo.packageName == sysPkg,
      );
      final userApp = state.appProfiles.firstWhere(
        (a) => a.appInfo.packageName == pkg,
      );
      expect(sysApp.assignedProfile, ProfileType.performance);
      expect(sysApp.directives?.fps, 120);
      expect(userApp.assignedProfile, ProfileType.powersave);
    },
  );

  test(
    'updating daemon debounce with includeSystemApps disabled preserves system apps',
    () async {
      final repo = _FakeConfigRepository(
        const ConfigData(
          entries: {
            sysPkg: AppProfileEntryData(
              profile: ProfileType.balanced,
              directives: AppDirectives(gbe: 1),
            ),
          },
          defaultProfile: ProfileType.balanced,
          screenOffProfile: ProfileType.powersave,
          appDebounceMs: 2000,
          existsOnDisk: true,
        ),
      );
      final apps = [
        makeApp(name: 'User App', packageName: pkg, isSystemApp: false),
        makeApp(name: 'System UI', packageName: sysPkg, isSystemApp: true),
      ];
      final container = makeContainer(repo, apps: apps);
      addTearDown(container.dispose);

      await container.read(appProfileProvider.future);
      await container.read(appProfileProvider.notifier).setDebounceMs(4000);

      expect(repo.lastSavedEntries?[sysPkg]?.profile, ProfileType.balanced);
      expect(repo.lastSavedEntries?[sysPkg]?.directives.gbe, 1);
    },
  );
}
