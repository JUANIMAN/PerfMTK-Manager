import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/logging/app_logger.dart';
import 'package:manager/core/providers/app_services_providers.dart';
import 'package:manager/core/providers/daemon_providers.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/app_profiles/data/config_repository.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_visibility_provider.dart';
import 'package:manager/features/app_profiles/presentation/config_repository_provider.dart';

class AppProfileState {
  final List<AppProfile> appProfiles;
  final Map<String, AppProfileEntryData> hiddenEntries;
  final ProfileType defaultProfile;
  final ProfileType screenOffProfile;
  final int appDebounceMs;
  final bool configExists;
  final bool includeSystemApps;

  const AppProfileState({
    required this.appProfiles,
    this.hiddenEntries = const {},
    required this.defaultProfile,
    required this.screenOffProfile,
    required this.appDebounceMs,
    required this.configExists,
    this.includeSystemApps = false,
  });

  AppProfileState copyWith({
    List<AppProfile>? appProfiles,
    Map<String, AppProfileEntryData>? hiddenEntries,
    ProfileType? defaultProfile,
    ProfileType? screenOffProfile,
    int? appDebounceMs,
    bool? configExists,
    bool? includeSystemApps,
  }) {
    return AppProfileState(
      appProfiles: appProfiles ?? this.appProfiles,
      hiddenEntries: hiddenEntries ?? this.hiddenEntries,
      defaultProfile: defaultProfile ?? this.defaultProfile,
      screenOffProfile: screenOffProfile ?? this.screenOffProfile,
      appDebounceMs: appDebounceMs ?? this.appDebounceMs,
      configExists: configExists ?? this.configExists,
      includeSystemApps: includeSystemApps ?? this.includeSystemApps,
    );
  }
}

/// Provider del estado de la configuración de app profiles.
final appProfileProvider =
    AsyncNotifierProvider<AppProfileNotifier, AppProfileState>(
      AppProfileNotifier.new,
    );

class AppProfileNotifier extends AsyncNotifier<AppProfileState> {
  ConfigRepository get _repository => ref.read(configRepositoryProvider);

  @override
  Future<AppProfileState> build() => _load(includeSystemApps: false);

  Future<AppProfileState> _load({required bool includeSystemApps}) async {
    final config = await _repository.loadConfig();
    final configExists = config.existsOnDisk;

    final installedApps = await ref
        .read(appNativeServiceProvider)
        .loadInstalledApps(includeSystemApps: includeSystemApps);

    final loadedPackages = {for (final app in installedApps) app.packageName};
    final hiddenEntries = Map<String, AppProfileEntryData>.unmodifiable({
      for (final entry in config.entries.entries)
        if (!loadedPackages.contains(entry.key)) entry.key: entry.value,
    });

    final appProfiles =
        installedApps.map((app) {
          final entry = config.entries[app.packageName];
          return AppProfile(
            appInfo: app,
            assignedProfile: entry?.profile,
            directives: entry?.directives,
          );
        }).toList()..sort(
          (a, b) => a.appInfo.name.toLowerCase().compareTo(
            b.appInfo.name.toLowerCase(),
          ),
        );

    return AppProfileState(
      appProfiles: appProfiles,
      hiddenEntries: hiddenEntries,
      defaultProfile: config.defaultProfile,
      screenOffProfile: config.screenOffProfile,
      appDebounceMs: config.appDebounceMs,
      configExists: configExists,
      includeSystemApps: includeSystemApps,
    );
  }

  /// Actualiza el perfil de una app específica (optimistic update)
  Future<void> setAppProfile(
    String packageName,
    ProfileType? profile, {
    AppDirectives? directives,
    bool replaceDirectives = false,
  }) async {
    final current = state.requireValue;

    var matchedLoaded = false;
    // Optimistic update: update in-memory list immediately
    final updatedList = current.appProfiles.map((app) {
      if (app.appInfo.packageName == packageName) {
        matchedLoaded = true;
        if (profile == null) {
          return app.copyWith(clearProfile: true, clearDirectives: true);
        }
        if (replaceDirectives) {
          return directives == null || directives.isEmpty
              ? app.copyWith(assignedProfile: profile, clearDirectives: true)
              : app.copyWith(assignedProfile: profile, directives: directives);
        }
        return app.copyWith(
          assignedProfile: profile,
          directives: directives ?? app.directives,
        );
      }
      return app;
    }).toList();

    Map<String, AppProfileEntryData>? updatedHidden;
    if (!matchedLoaded && current.hiddenEntries.containsKey(packageName)) {
      final copy = Map<String, AppProfileEntryData>.from(current.hiddenEntries);
      if (profile == null) {
        copy.remove(packageName);
      } else {
        final prev = copy[packageName]!;
        final nextDirectives = replaceDirectives
            ? (directives ?? const AppDirectives())
            : (directives ?? prev.directives);
        copy[packageName] = AppProfileEntryData(
          profile: profile,
          directives: nextDirectives,
        );
      }
      updatedHidden = Map<String, AppProfileEntryData>.unmodifiable(copy);
    }

    await _persistOptimistic(
      current.copyWith(
        appProfiles: updatedList,
        hiddenEntries: updatedHidden,
        configExists: true,
      ),
      previous: current,
      ensureVisible: !current.configExists,
    );
  }

  /// Actualiza el perfil por defecto
  Future<void> setDefaultProfile(ProfileType profile) async {
    final current = state.requireValue;
    final next = current.copyWith(defaultProfile: profile);
    state = AsyncData(next);
    try {
      if (current.configExists) {
        final updated = await _repository.updateDefaultProfile(profile);
        if (!updated) {
          await _repository.saveConfig(
            _entriesFor(next),
            next.defaultProfile,
            next.screenOffProfile,
            next.appDebounceMs,
          );
        }
      } else {
        await _repository.saveConfig(
          _entriesFor(next),
          next.defaultProfile,
          next.screenOffProfile,
          next.appDebounceMs,
        );
      }
    } on Object catch (error, stackTrace) {
      if (identical(state.value, next)) state = AsyncData(current);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  /// Actualiza el perfil de pantalla apagada
  Future<void> setScreenOffProfile(ProfileType profile) async {
    final current = state.requireValue;
    await _persistOptimistic(
      current.copyWith(screenOffProfile: profile),
      previous: current,
    );
  }

  /// Actualiza el debounce de cambio de app
  Future<void> setDebounceMs(int ms) async {
    final current = state.requireValue;
    final clamped = ms.clamp(100, 10000);
    await _persistOptimistic(
      current.copyWith(appDebounceMs: clamped),
      previous: current,
    );
  }

  Future<void> _persistOptimistic(
    AppProfileState next, {
    required AppProfileState previous,
    bool ensureVisible = false,
  }) async {
    state = AsyncData(next);

    try {
      await _repository.saveConfig(
        _entriesFor(next),
        next.defaultProfile,
        next.screenOffProfile,
        next.appDebounceMs,
      );
    } on Object catch (error, stackTrace) {
      // Do not roll back a newer optimistic update that is already queued.
      if (identical(state.value, next)) state = AsyncData(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }

    if (ensureVisible) {
      try {
        await ref.read(appProfileVisibilityProvider.notifier).show();
      } on Exception catch (e) {
        // The on-disk config remains authoritative for visibility on restart.
        AppLogger.warn('AppProfiles', 'could not persist tab visibility', e);
      }
    }
  }

  Map<String, AppProfileEntryData> _entriesFor(AppProfileState source) => {
    ...source.hiddenEntries,
    for (final app in source.appProfiles)
      if (app.assignedProfile != null)
        app.appInfo.packageName: AppProfileEntryData(
          profile: app.assignedProfile!,
          directives: app.directives ?? const AppDirectives(),
        ),
  };

  /// Cambia si se muestran apps del sistema y recarga la lista
  Future<void> toggleSystemApps(bool include) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(includeSystemApps: include));
  }

  /// Recarga la lista de apps instaladas
  Future<void> reloadInstalledApps() async {
    final include = state.value?.includeSystemApps ?? false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(includeSystemApps: include));
  }

  /// Elimina la configuración y oculta la pestaña App Profiles
  Future<void> deleteConfiguration() async {
    await _repository.deleteConfig();
    await ref.read(appProfileVisibilityProvider.notifier).hide();
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(includeSystemApps: false));
  }

  /// Restablece todas las escalas de resolución aplicadas a juegos y limpia
  /// `downscale=` en `app_profiles.conf` para evitar que se reapliquen al recargar.
  Future<void> resetDownscale() async {
    await ref.read(daemonGatewayProvider).resetGameDownscale();

    final current = state.value;
    if (current == null || !current.configExists) return;

    var changed = false;
    final updatedApps = [
      for (final app in current.appProfiles)
        if (app.directives?.downscalePct != null)
          () {
            changed = true;
            final cleared = app.directives!.copyWith(clearDownscalePct: true);
            return cleared.isEmpty
                ? app.copyWith(clearDirectives: true)
                : app.copyWith(directives: cleared);
          }()
        else
          app,
    ];

    final updatedHidden = <String, AppProfileEntryData>{};
    for (final entry in current.hiddenEntries.entries) {
      final dirs = entry.value.directives;
      if (dirs.downscalePct != null) {
        changed = true;
        updatedHidden[entry.key] = AppProfileEntryData(
          profile: entry.value.profile,
          directives: dirs.copyWith(clearDownscalePct: true),
        );
      } else {
        updatedHidden[entry.key] = entry.value;
      }
    }

    if (!changed) return;

    await _persistOptimistic(
      current.copyWith(
        appProfiles: updatedApps,
        hiddenEntries: Map<String, AppProfileEntryData>.unmodifiable(
          updatedHidden,
        ),
      ),
      previous: current,
    );
  }

  /// Expone si existe configuración en disco
  bool get hasConfig => state.value?.configExists ?? false;
}

enum AppFilterType { all, configured, notConfigured }

/// Warms installed-app metadata and icons shortly after first paint, only when
/// the App Profiles tab is visible. Failures are ignored: the tab has its own
/// retry UI.
final appProfilesPreloadProvider = FutureProvider<void>((ref) async {
  final isVisible = await ref.watch(appProfileVisibilityProvider.future);
  if (!isVisible) return;

  // Keep first paint responsive, then warm installed app metadata/icons.
  await Future<void>.delayed(const Duration(milliseconds: 250));
  await ref.watch(appProfileProvider.future);
});
