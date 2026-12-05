import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Machined Panel for configuring daemon parameters inside modal sheet.
class DaemonSettingsCard extends StatefulWidget {
  final AppProfileState state;
  final VoidCallback onPickScreenOffProfile;
  final ValueChanged<int> onCommitDebounce;

  const DaemonSettingsCard({
    super.key,
    required this.state,
    required this.onPickScreenOffProfile,
    required this.onCommitDebounce,
  });

  @override
  State<DaemonSettingsCard> createState() => _DaemonSettingsCardState();
}

class _DaemonSettingsCardState extends State<DaemonSettingsCard> {
  int? _debounceDraftMs;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isConfigured = state.configExists;
    final pc = context.perfColors;

    return MachinedPanel(
      radius: 20,
      child: IgnorePointer(
        ignoring: !isConfigured,
        child: AnimatedOpacity(
          duration: AppConstants.animationFast,
          opacity: isConfigured ? 1.0 : AppConstants.opacityDisabled,
          child: Column(
            children: [
              _buildScreenOffRow(context, state),
              Divider(height: 1, color: pc.border),
              _buildDebounceRow(context, state),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreenOffRow(BuildContext context, AppProfileState state) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, state.screenOffProfile);
    final icon = ProfileUtils.iconFor(state.screenOffProfile);

    return InkWell(
      onTap: state.configExists
          ? () {
              HapticFeedback.lightImpact();
              widget.onPickScreenOffProfile();
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing16,
          vertical: AppConstants.spacing14,
        ),
        child: Row(
          children: [
            Icon(
              Icons.bedtime_rounded,
              size: AppConstants.iconSizeMedium,
              color: pc.accent,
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
            const SizedBox(width: AppConstants.spacing8),
            CockpitChip(
              icon: icon,
              label: ProfileUtils.nameFor(context, state.screenOffProfile),
              backgroundColor: color.withValues(alpha: 0.12),
              borderColor: color.withValues(alpha: 0.4),
              foregroundColor: color,
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: cs.onSurfaceVariant,
              size: AppConstants.iconSizeMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebounceRow(BuildContext context, AppProfileState state) {
    final theme = Theme.of(context);
    final pc = context.perfColors;
    final debounce = _debounceDraftMs ?? state.appDebounceMs;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        AppConstants.spacing14,
        AppConstants.spacing16,
        AppConstants.spacing8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timer_outlined,
                size: AppConstants.iconSizeMedium,
                color: pc.accent,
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
                label: '${debounce}ms',
                backgroundColor: pc.accent.withValues(alpha: 0.12),
                borderColor: pc.accent.withValues(alpha: 0.4),
                foregroundColor: pc.accent,
              ),
            ],
          ),
          Slider(
            value: debounce.toDouble().clamp(500.0, 10000.0),
            min: 500,
            max: 10000,
            divisions: 38,
            onChanged: (value) {
              final snapped = (value / 250).round() * 250;
              if (_debounceDraftMs != snapped) {
                setState(() => _debounceDraftMs = snapped);
              }
            },
            onChangeEnd: (value) {
              HapticFeedback.selectionClick();
              final snapped = (value / 250).round() * 250;
              widget.onCommitDebounce(snapped);
            },
          ),
        ],
      ),
    );
  }
}
