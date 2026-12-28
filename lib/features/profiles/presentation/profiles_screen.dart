import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/profiles/presentation/widgets/hardware_telemetry_card.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_button.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/system_provider.dart';
import 'package:manager/features/system/presentation/telemetry_history_provider.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilesScreen extends ConsumerStatefulWidget {
  const ProfilesScreen({super.key});

  @override
  ConsumerState<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends ConsumerState<ProfilesScreen> {
  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      systemStateProvider.select((s) => s.isLoading && !s.hasValue),
    );
    final error = ref.watch(
      systemStateProvider.select(
        (s) => s.hasError && !s.hasValue ? s.error : null,
      ),
    );

    return Scaffold(
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? _buildErrorView(error)
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: () => ref.read(systemStateProvider.notifier).refresh(),
      child: CustomScrollView(
        key: const PageStorageKey('profiles_scroll_view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacing16,
              AppConstants.spacing10,
              AppConstants.spacing16,
              AppConstants.spacing80 + AppConstants.spacing24,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Machined Drive-Mode Deck (2x2 Tiles + Context Chip)
                  const _DriveModeDeckHeader(),
                  const SizedBox(height: AppConstants.spacing10),
                  _ProfileGridSection(onSelectProfile: _setProfile),
                  const SizedBox(height: AppConstants.spacing16),

                  // 2. Unified Silicon Die & Telemetry Panel
                  const _HardwareTelemetrySection(),
                ],
              ),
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
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: AppConstants.spacing20),
            Text(
              context.l10n.snackBarText,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.spacing24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(context.l10n.retry),
                  onPressed: () => ref.refresh(systemStateProvider),
                ),
                const SizedBox(width: AppConstants.spacing12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(context.l10n.snackBarLabel),
                  onPressed: _launchUrl,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setProfile(ProfileType profile) async {
    try {
      await ref.read(systemStateProvider.notifier).setProfile(profile);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.profileApplied(
                ProfileUtils.nameFor(context, profile),
              ),
            ),
          ),
        );
    } on Exception catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.snackBarText),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  }

  Future<void> _launchUrl() async {
    final uri = Uri.parse(
      'https://github.com/JUANIMAN/PerfMTK/releases/latest',
    );
    try {
      await launchUrl(uri);
    } on Exception catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.downloadMess)),
        );
      }
    }
  }
}

// ── Drive Mode Deck Header with Active App/Global Context Chip ──────────────
class _DriveModeDeckHeader extends ConsumerWidget {
  const _DriveModeDeckHeader();

  bool _isGlobalApp(String app) =>
      app.isEmpty ||
      app == 'none' ||
      app == 'com.perfmtk.manager' ||
      app == 'com.perfmtk.manager.debug';

  String _displayAppName(BuildContext context, String app) {
    if (_isGlobalApp(app)) return context.l10n.modeGlobal.toUpperCase();
    return app;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      systemStateProvider.select(
        (s) => s.value?.currentProfile ?? ProfileType.balanced,
      ),
    );
    final app = ref.watch(
      systemStateProvider.select((s) => s.value?.currentApp ?? ''),
    );
    final isChanging = ref.watch(isChangingProfileProvider);
    final color = ProfileUtils.colorForContext(context, profile);

    return CockpitSectionHeader(
      title: context.l10n.switchProfileHeader.toUpperCase(),
      trailing: CockpitChip(
        label: isChanging
            ? context.l10n.applying.toUpperCase()
            : _displayAppName(context, app),
        dotColor: color,
      ),
    );
  }
}

// ── Profile Grid Section (2x2 Machined Tiles) ───────────────────────────────
class _ProfileGridSection extends ConsumerWidget {
  final Future<void> Function(ProfileType) onSelectProfile;

  const _ProfileGridSection({required this.onSelectProfile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentProfile = ref.watch(
      systemStateProvider.select(
        (s) => s.value?.currentProfile ?? ProfileType.balanced,
      ),
    );
    final isChanging = ref.watch(isChangingProfileProvider);

    return AbsorbPointer(
      absorbing: isChanging,
      child: AnimatedOpacity(
        duration: AppConstants.animationFast,
        opacity: isChanging ? AppConstants.opacityDisabled : 1.0,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ProfileButton(
                    profile: ProfileType.performance,
                    isSelected: currentProfile == ProfileType.performance,
                    onTap: () => onSelectProfile(ProfileType.performance),
                  ),
                ),
                const SizedBox(width: AppConstants.spacing8),
                Expanded(
                  child: ProfileButton(
                    profile: ProfileType.balanced,
                    isSelected: currentProfile == ProfileType.balanced,
                    onTap: () => onSelectProfile(ProfileType.balanced),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing8),
            Row(
              children: [
                Expanded(
                  child: ProfileButton(
                    profile: ProfileType.powersave,
                    isSelected: currentProfile == ProfileType.powersave,
                    onTap: () => onSelectProfile(ProfileType.powersave),
                  ),
                ),
                const SizedBox(width: AppConstants.spacing8),
                Expanded(
                  child: ProfileButton(
                    profile: ProfileType.powersavePlus,
                    isSelected: currentProfile == ProfileType.powersavePlus,
                    onTap: () => onSelectProfile(ProfileType.powersavePlus),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hardware Telemetry Section ──────────────────────────────────────────────
class _HardwareTelemetrySection extends ConsumerWidget {
  const _HardwareTelemetrySection();

  static bool hasTelemetry(SystemState s) =>
      s.cpuClusters.isNotEmpty ||
      s.gpuFreq.isNotEmpty ||
      s.dramFreq.isNotEmpty ||
      s.socTempC != null ||
      s.batteryTempC != null ||
      s.chargeBypass ||
      s.batteryCapacityPct != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(systemStateProvider).value;
    if (state == null || !hasTelemetry(state)) return const SizedBox.shrink();
    final deviceConfig = ref.watch(deviceConfigProvider).value;
    final history = ref.watch(telemetryHistoryProvider);
    final hasHardwareBypass = deviceConfig?.hasHardwareBypass ?? false;
    final liveColor = context.perfColors.live;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CockpitSectionHeader(
          title: context.l10n.hardwareMonitorHeader.toUpperCase(),
          trailing: CockpitChip(
            label: context.l10n.liveBadge.toUpperCase(),
            dotColor: liveColor,
            backgroundColor: liveColor.withValues(alpha: 0.12),
            borderColor: liveColor.withValues(alpha: 0.35),
            foregroundColor: liveColor,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          ),
        ),
        const SizedBox(height: AppConstants.spacing10),
        HardwareTelemetryCard(
          state: state,
          hasHardwareBypass: hasHardwareBypass,
          deviceConfig: deviceConfig,
          history: history,
        ),
      ],
    );
  }
}
