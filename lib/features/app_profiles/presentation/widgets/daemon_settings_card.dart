import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 machined controls for configuring daemon parameters inside the bottom sheet.
class DaemonSettingsCard extends StatefulWidget {
  final AppProfileState state;
  final bool hasGameDownscale;
  final ValueChanged<ProfileType> onSelectScreenOffProfile;
  final ValueChanged<int> onCommitDebounce;
  final Future<bool> Function()? onResetDownscale;

  const DaemonSettingsCard({
    super.key,
    required this.state,
    this.hasGameDownscale = false,
    required this.onSelectScreenOffProfile,
    required this.onCommitDebounce,
    this.onResetDownscale,
  });

  @override
  State<DaemonSettingsCard> createState() => _DaemonSettingsCardState();
}

class _DaemonSettingsCardState extends State<DaemonSettingsCard> {
  static const int _minDebounceMs = 100;
  static const int _maxDebounceMs = 10000;
  static const int _stepDebounceMs = 250;

  static const _delayPresets = <({int ms, String label})>[
    (ms: 500, label: '0.5s'),
    (ms: 1000, label: '1s'),
    (ms: 2000, label: '2s'),
    (ms: 3000, label: '3s'),
    (ms: 5000, label: '5s'),
  ];

  int? _debounceDraftMs;
  bool _isResettingDownscale = false;

  @override
  void didUpdateWidget(covariant DaemonSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.appDebounceMs != oldWidget.state.appDebounceMs) {
      _debounceDraftMs = null;
    }
  }

  String _formatDelaySeconds(int ms) {
    final decimals = (ms % 1000 == 0 || ms % 100 == 0) ? 1 : 2;
    return '${(ms / 1000).toStringAsFixed(decimals)}s';
  }

  void _commitDebounce(int targetMs) {
    final clamped = targetMs.clamp(_minDebounceMs, _maxDebounceMs);
    HapticFeedback.selectionClick();
    setState(() => _debounceDraftMs = clamped);
    widget.onCommitDebounce(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isConfigured = state.configExists;
    final pc = context.perfColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IgnorePointer(
          ignoring: !isConfigured,
          child: AnimatedOpacity(
            duration: AppConstants.animationFast,
            opacity: isConfigured ? 1.0 : AppConstants.opacityDisabled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildScreenOffSection(context, state),
                Divider(height: 24, color: pc.border),
                _buildDebounceSection(context, state),
              ],
            ),
          ),
        ),
        if (widget.hasGameDownscale) ...[
          Divider(height: 24, color: pc.border),
          _buildResetDownscaleSection(context),
        ],
      ],
    );
  }

  Widget _buildScreenOffSection(BuildContext context, AppProfileState state) {
    final theme = Theme.of(context);
    final profileColor = ProfileUtils.colorForContext(
      context,
      state.screenOffProfile,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: profileColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: profileColor.withValues(alpha: 0.35),
                  width: 1.0,
                ),
              ),
              child: Icon(
                Icons.bedtime_rounded,
                size: 17,
                color: profileColor,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.screenOffProfile,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.screenOffProfileDesc,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            for (var i = 0; i < ProfileType.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _buildProfileTile(
                  context,
                  ProfileType.values[i],
                  ProfileType.values[i] == state.screenOffProfile,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildProfileTile(
    BuildContext context,
    ProfileType profile,
    bool selected,
  ) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final color = ProfileUtils.colorForContext(context, profile);
    final label = ProfileUtils.shortNameFor(context, profile);

    return Semantics(
      button: true,
      selected: selected,
      label: ProfileUtils.nameFor(context, profile),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!selected) {
              HapticFeedback.selectionClick();
              widget.onSelectScreenOffProfile(profile);
            }
          },
          borderRadius: BorderRadius.circular(9),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : pc.inset,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: selected ? color : pc.border,
                width: selected ? 1.3 : 1.0,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    ProfileUtils.iconFor(profile),
                    size: 14,
                    color: selected ? color : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    style: CockpitMono.style(
                      context,
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? color : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDebounceSection(BuildContext context, AppProfileState state) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final debounce = (_debounceDraftMs ?? state.appDebounceMs).clamp(
      _minDebounceMs,
      _maxDebounceMs,
    );
    final canDecrement = debounce > _minDebounceMs;
    final canIncrement = debounce < _maxDebounceMs;

    return Column(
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
                  color: pc.accent.withValues(alpha: 0.35),
                  width: 1.0,
                ),
              ),
              child: Icon(
                Icons.timer_outlined,
                size: 17,
                color: pc.accent,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.appDebounceMs,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.appDebounceMsDesc,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CockpitChip(
              label: _formatDelaySeconds(debounce),
              backgroundColor: pc.accent.withValues(alpha: 0.12),
              borderColor: pc.accent.withValues(alpha: 0.4),
              foregroundColor: pc.accent,
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            for (var i = 0; i < _delayPresets.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _buildDelayPreset(
                  context,
                  _delayPresets[i].ms,
                  _delayPresets[i].label,
                  debounce == _delayPresets[i].ms,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppConstants.spacing10),
        RecessedInset(
          radius: 12,
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              _buildStepButton(
                context,
                icon: Icons.remove_rounded,
                enabled: canDecrement,
                onTap: () => _commitDebounce(debounce - _stepDebounceMs),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(debounce / 1000).toStringAsFixed(2)} s',
                      style: CockpitMono.style(
                        context,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '$debounce ms  ·  ${context.l10n.fineAdjustStep}',
                      style: CockpitMono.style(
                        context,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildStepButton(
                context,
                icon: Icons.add_rounded,
                enabled: canIncrement,
                onTap: () => _commitDebounce(debounce + _stepDebounceMs),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDelayPreset(
    BuildContext context,
    int ms,
    String label,
    bool selected,
  ) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _commitDebounce(ms),
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? pc.accent.withValues(alpha: 0.14) : pc.inset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? pc.accent : pc.border,
            width: selected ? 1.3 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: CockpitMono.style(
            context,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? pc.accent : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _handleResetDownscale() async {
    final callback = widget.onResetDownscale;
    if (callback == null || _isResettingDownscale) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;

    unawaited(HapticFeedback.lightImpact());
    setState(() => _isResettingDownscale = true);
    var ok = false;
    try {
      ok = await callback();
    } on Object {
      ok = false;
    } finally {
      if (mounted) {
        setState(() => _isResettingDownscale = false);
      }
    }

    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok ? l10n.resetDownscaleSuccess : l10n.resetDownscaleFailed,
          ),
          backgroundColor: ok ? null : errorColor,
        ),
      );
  }

  Widget _buildResetDownscaleSection(BuildContext context) {
    final theme = Theme.of(context);
    final pc = context.perfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: pc.warm.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: pc.warm.withValues(alpha: 0.35),
                  width: 1.0,
                ),
              ),
              child: Icon(
                Icons.aspect_ratio_rounded,
                size: 17,
                color: pc.warm,
              ),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.resetDownscaleTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.resetDownscaleDesc,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isResettingDownscale ? null : _handleResetDownscale,
            style: OutlinedButton.styleFrom(
              foregroundColor: pc.warm,
              side: BorderSide(color: pc.warm.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: _isResettingDownscale
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: pc.warm,
                    ),
                  )
                : const Icon(Icons.restore_rounded, size: 17),
            label: Text(
              context.l10n.resetDownscaleButton,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepButton(
    BuildContext context, {
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: pc.panel,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: pc.border, width: 1.0),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? cs.onSurface
                : cs.onSurfaceVariant.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
