import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/core/logging/app_logger.dart';
import 'package:manager/core/providers/app_services_providers.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_profile_item.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_search_bar.dart';
import 'package:manager/features/app_profiles/presentation/widgets/daemon_settings_card.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

/// V4.1 Direct Inline App Profiles screen: slim pinned Search + System toggle bar
/// (no redundant filter tabs), Daemon Settings card, gradient-washed Active Rules
/// cards, and joined Other Apps catalog rows below.
class AppProfilesScreen extends ConsumerStatefulWidget {
  const AppProfilesScreen({super.key});

  @override
  ConsumerState<AppProfilesScreen> createState() => _AppProfilesScreenState();
}

class _AppProfilesScreenState extends ConsumerState<AppProfilesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _showBackToTopButton = ValueNotifier<bool>(false);

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _showBackToTopButton.dispose();
    super.dispose();
  }

  void _handleScroll() {
    final shouldShow = _scrollController.offset >= 300;
    if (_showBackToTopButton.value != shouldShow) {
      _showBackToTopButton.value = shouldShow;
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: AppConstants.animationNormal,
      curve: Curves.easeOut,
    );
    HapticFeedback.lightImpact();
  }

  String _formatDelay(int ms) {
    final decimals = (ms % 1000 == 0 || ms % 100 == 0) ? 1 : 2;
    return '${(ms / 1000).toStringAsFixed(decimals)}s';
  }

  ({List<AppProfile> configured, List<AppProfile> other}) _splitAndSort(
    List<AppProfile> rawProfiles,
  ) {
    final Iterable<AppProfile> source;
    if (_searchQuery.isEmpty) {
      source = rawProfiles;
    } else {
      final lowerQuery = _searchQuery.toLowerCase();
      source = rawProfiles.where((app) {
        return app.appInfo.name.toLowerCase().contains(lowerQuery) ||
            app.appInfo.packageName.toLowerCase().contains(lowerQuery);
      });
    }

    final configured = <AppProfile>[];
    final other = <AppProfile>[];
    for (final app in source) {
      if (app.isConfigured) {
        configured.add(app);
      } else {
        other.add(app);
      }
    }

    configured.sort((a, b) {
      final profileOrder = ProfileType.values
          .indexOf(a.assignedProfile!)
          .compareTo(ProfileType.values.indexOf(b.assignedProfile!));
      if (profileOrder != 0) return profileOrder;
      return a.appInfo.name.toLowerCase().compareTo(
        b.appInfo.name.toLowerCase(),
      );
    });
    other.sort(
      (a, b) => a.appInfo.name.toLowerCase().compareTo(
        b.appInfo.name.toLowerCase(),
      ),
    );
    return (configured: configured, other: other);
  }

  @override
  Widget build(BuildContext context) {
    final appProfileAsync = ref.watch(appProfileProvider);

    return Scaffold(
      body: appProfileAsync.when(
        data: _buildScrollBody,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _buildErrorView(error),
      ),
      floatingActionButton: ValueListenableBuilder<bool>(
        valueListenable: _showBackToTopButton,
        builder: (context, show, child) {
          final pc = context.perfColors;
          final cs = Theme.of(context).colorScheme;
          final isDark = context.isDarkMode;
          return AnimatedSwitcher(
            duration: AppConstants.animationFast,
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: show
                ? Padding(
                    key: const ValueKey('back_to_top'),
                    padding: const EdgeInsets.only(bottom: 70),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: pc.panel,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: pc.border, width: 1.0),
                        boxShadow: isDark
                            ? const [
                                BoxShadow(
                                  color: Color(0x66000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 5),
                                ),
                              ]
                            : const [
                                BoxShadow(
                                  color: Color(0x120F0F14),
                                  blurRadius: 12,
                                  offset: Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _scrollToTop,
                          child: Center(
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              size: 19,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  Widget _buildScrollBody(AppProfileState state) {
    final (:configured, :other) = _splitAndSort(state.appProfiles);
    final device = ref.watch(deviceConfigProvider).value;
    final hasHardwareBypass = device?.hasHardwareBypass ?? false;
    final maxDisplayFps = device?.maxDisplayFps ?? 120;
    final hasGbe = device?.hasGbe ?? true;
    final hasGameDownscale = device?.hasGameDownscale ?? false;
    final isLoading = ref.watch(appProfileProvider).isLoading;
    final cs = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(appIconCacheProvider).clear();
        await ref.read(appProfileProvider.notifier).reloadInstalledApps();
      },
      child: CustomScrollView(
        key: const PageStorageKey('app_profiles_list_view'),
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // 1. Daemon Settings Card (also accessible without app_profiles.conf when downscale is supported)
          SliverToBoxAdapter(
            child: (state.configExists || hasGameDownscale)
                ? _buildDaemonCard(context, state)
                : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing12,
                AppConstants.spacing16,
                AppConstants.spacing4,
              ),
              child: Text(
                context.l10n.appProfilesDescription,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ),

          // 2. Slim Pinned Search + System Apps Toggle Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickySearchBarDelegate(
              extent: 63.0,
              builder: (context, overlapsContent) => _buildStickySearchRow(
                context,
                state: state,
                isLoading: isLoading,
                overlapsContent: overlapsContent,
              ),
            ),
          ),

          // 3. Filtered In-Place Sections
          if (configured.isEmpty && other.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(),
            )
          else ...[
            if (configured.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: CockpitSectionHeader(
                    title:
                        '${context.l10n.activeRulesHeader.toUpperCase()} (${configured.length})',
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: configured.length,
                  itemBuilder: (context, index) => _buildProfileItem(
                    configured[index],
                    hasHardwareBypass: hasHardwareBypass,
                    maxDisplayFps: maxDisplayFps,
                    hasGbe: hasGbe,
                    hasGameDownscale: hasGameDownscale,
                    isFirst: true,
                    isLast: true,
                  ),
                ),
              ),
            ],
            if (other.isNotEmpty) ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  configured.isNotEmpty ? 8 : 14,
                  16,
                  8,
                ),
                sliver: SliverToBoxAdapter(
                  child: CockpitSectionHeader(
                    title:
                        '${context.l10n.otherAppsHeader.toUpperCase()} (${other.length})',
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: other.length,
                  itemBuilder: (context, index) => _buildProfileItem(
                    other[index],
                    hasHardwareBypass: hasHardwareBypass,
                    maxDisplayFps: maxDisplayFps,
                    hasGbe: hasGbe,
                    hasGameDownscale: hasGameDownscale,
                    isFirst: index == 0,
                    isLast: index == other.length - 1,
                  ),
                ),
              ),
            ],
          ],

          const SliverToBoxAdapter(
            child: SizedBox(
              height: AppConstants.spacing80 + AppConstants.spacing16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickySearchRow(
    BuildContext context, {
    required AppProfileState state,
    required bool isLoading,
    required bool overlapsContent,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: AppSearchBar(
                      controller: _searchController,
                      searchQuery: _searchQuery,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      onClear: () => setState(() => _searchQuery = ''),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: context.l10n.includeSystemApps,
                    child: AnimatedContainer(
                      duration: AppConstants.animationFast,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: state.includeSystemApps
                            ? pc.accent.withValues(alpha: 0.12)
                            : pc.panel,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              state.includeSystemApps ? pc.accent : pc.border,
                          width: 1.0,
                        ),
                      ),
                      child: IgnorePointer(
                        ignoring: isLoading,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            ref
                                .read(appProfileProvider.notifier)
                                .toggleSystemApps(!state.includeSystemApps);
                          },
                          child: Icon(
                            Icons.security_rounded,
                            size: 18,
                            color: state.includeSystemApps
                                ? pc.accent
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 1,
            color: overlapsContent ? pc.border : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildDaemonCard(BuildContext context, AppProfileState state) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: MachinedPanel(
        radius: 18,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              _showDaemonSettingsSheet(state);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: pc.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: pc.accent.withValues(alpha: 0.32),
                        width: 1.0,
                      ),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: pc.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.daemonSettings,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          _buildDaemonSummarySpan(context, state),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextSpan _buildDaemonSummarySpan(
    BuildContext context,
    AppProfileState state,
  ) {
    final cs = Theme.of(context).colorScheme;
    final baseStyle = CockpitMono.style(
      context,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: cs.onSurfaceVariant,
    );
    final profileLabel = ProfileUtils.shortNameFor(
      context,
      state.screenOffProfile,
    );
    final delayLabel = _formatDelay(state.appDebounceMs);
    final summary = context.l10n.daemonSummary(profileLabel, delayLabel);

    final profileColor = ProfileUtils.colorForContext(
      context,
      state.screenOffProfile,
    );

    final profileIdx = profileLabel.isNotEmpty
        ? summary.indexOf(profileLabel)
        : -1;
    var delayIdx = delayLabel.isNotEmpty ? summary.indexOf(delayLabel) : -1;
    if (profileIdx != -1 && delayIdx != -1) {
      final profileEnd = profileIdx + profileLabel.length;
      final delayEnd = delayIdx + delayLabel.length;
      final overlaps = delayIdx < profileEnd && profileIdx < delayEnd;
      if (overlaps) {
        delayIdx = summary.indexOf(delayLabel, profileEnd);
      }
    }

    final highlights =
        <({int start, int end, TextStyle style})>[
          if (profileIdx != -1)
            (
              start: profileIdx,
              end: profileIdx + profileLabel.length,
              style: baseStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: profileColor,
              ),
            ),
          if (delayIdx != -1)
            (
              start: delayIdx,
              end: delayIdx + delayLabel.length,
              style: baseStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
        ]..sort((a, b) => a.start.compareTo(b.start));

    if (highlights.isEmpty) {
      return TextSpan(text: summary, style: baseStyle);
    }

    final children = <InlineSpan>[];
    var cursor = 0;
    for (final h in highlights) {
      if (h.start < cursor) continue;
      if (h.start > cursor) {
        children.add(TextSpan(text: summary.substring(cursor, h.start)));
      }
      children.add(
        TextSpan(text: summary.substring(h.start, h.end), style: h.style),
      );
      cursor = h.end;
    }
    if (cursor < summary.length) {
      children.add(TextSpan(text: summary.substring(cursor)));
    }

    return TextSpan(style: baseStyle, children: children);
  }

  Widget _buildProfileItem(
    AppProfile appProfile, {
    required bool hasHardwareBypass,
    required int maxDisplayFps,
    required bool hasGbe,
    required bool hasGameDownscale,
    required bool isFirst,
    required bool isLast,
  }) {
    return AppProfileItem(
      key: ValueKey(appProfile.appInfo.packageName),
      app: appProfile.appInfo,
      currentProfile: appProfile.assignedProfile,
      currentDirectives: appProfile.directives,
      isSystemApp: appProfile.appInfo.isSystemApp,
      hasHardwareBypass: hasHardwareBypass,
      maxDisplayFps: maxDisplayFps,
      hasGbe: hasGbe,
      hasGameDownscale: hasGameDownscale,
      isFirst: isFirst,
      isLast: isLast,
      onProfileSelected: (profile, directives) => _setAppProfile(
        appProfile.appInfo.packageName,
        appProfile.appInfo.name,
        profile,
        directives: directives,
      ),
    );
  }

  void _showDaemonSettingsSheet(AppProfileState initialState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Consumer(
        builder: (context, sheetRef, _) {
          final current =
              sheetRef.watch(appProfileProvider).value ?? initialState;
          final hasGameDownscale =
              sheetRef.watch(deviceConfigProvider).value?.hasGameDownscale ??
              false;
          final pc = context.perfColors;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                2,
                AppConstants.spacing16,
                AppConstants.spacing20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: pc.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: pc.accent.withValues(alpha: 0.32),
                            width: 1.0,
                          ),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: pc.accent,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: Text(
                          context.l10n.daemonSettings,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 24, color: pc.border),
                  DaemonSettingsCard(
                    state: current,
                    hasGameDownscale: hasGameDownscale,
                    onSelectScreenOffProfile: _setScreenOffProfile,
                    onCommitDebounce: _commitDebounce,
                    onResetDownscale: _resetDownscale,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final pc = context.perfColors;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RecessedInset(
            radius: 20,
            padding: const EdgeInsets.all(AppConstants.spacing20),
            child: Icon(
              _searchQuery.isNotEmpty
                  ? Icons.search_off_rounded
                  : Icons.apps_outage_rounded,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Text(
            _searchQuery.isNotEmpty
                ? context.l10n.noSearchResults
                : context.l10n.noAppsFound,
            style: CockpitMono.style(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: pc.navIdle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(Object error) {
    return Center(
      child: Padding(
        padding: AppConstants.paddingNormal,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacing20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: AppConstants.spacing16),
            Text(
              context.l10n.errorLoadingApps,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppConstants.spacing16),
            FilledButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.retry),
              onPressed: () => ref.refresh(appProfileProvider),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _commitDebounce(int value) async {
    try {
      await ref.read(appProfileProvider.notifier).setDebounceMs(value);
    } on Exception catch (_) {
      _showSaveError();
    }
  }

  Future<void> _setAppProfile(
    String packageName,
    String appName,
    ProfileType? profile, {
    AppDirectives? directives,
  }) async {
    try {
      await ref.read(appProfileProvider.notifier).setAppProfile(
            packageName,
            profile,
            directives: directives,
            replaceDirectives: true,
          );
      if (mounted) _showProfileChangedSnackbar(appName, profile);
    } on Exception catch (_) {
      _showSaveError();
    }
  }

  Future<void> _setScreenOffProfile(ProfileType profile) async {
    try {
      await ref.read(appProfileProvider.notifier).setScreenOffProfile(profile);
    } on Exception catch (_) {
      _showSaveError();
    }
  }

  Future<bool> _resetDownscale() async {
    try {
      await ref.read(appProfileProvider.notifier).resetDownscale();
      return true;
    } on Exception catch (e) {
      AppLogger.warn('AppProfiles', 'resetDownscale failed', e);
      return false;
    }
  }

  void _showSaveError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.configSaveError),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
  }

  void _showProfileChangedSnackbar(String appName, ProfileType? newProfile) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          newProfile == null
              ? context.l10n.profileReset(appName)
              : context.l10n.profileSet(
                  appName,
                  ProfileUtils.nameFor(context, newProfile),
                ),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class _StickySearchBarDelegate extends SliverPersistentHeaderDelegate {
  final double extent;
  final Widget Function(BuildContext context, bool overlapsContent) builder;

  const _StickySearchBarDelegate({
    required this.extent,
    required this.builder,
  });

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => builder(context, overlapsContent);

  @override
  bool shouldRebuild(covariant _StickySearchBarDelegate oldDelegate) => true;
}
