import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// Hardware Touch & Digitizer Booster card — Game Mode, THP Smoothing & Sensor Boost
class TouchCard extends StatelessWidget {
  final bool gameMode;
  final bool thpSmooth;
  final bool sensorBoost;
  final Color color;
  final void Function({
    required bool gameMode,
    required bool thpSmooth,
    required bool sensorBoost,
  }) onChanged;

  const TouchCard({
    super.key,
    required this.gameMode,
    required this.thpSmooth,
    this.sensorBoost = false,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SectionCard(
      title: context.l10n.touchBoosterTitle,
      icon: Icons.touch_app_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Switch 1: Game Mode & 480Hz Report Rate ───────────────────────
          _buildSwitchRow(
            context: context,
            title: context.l10n.touchGameMode,
            subtitle: context.l10n.touchGameModeDesc,
            value: gameMode,
            onChanged: (v) => onChanged(
              gameMode: v,
              thpSmooth: thpSmooth,
              sensorBoost: sensorBoost,
            ),
          ),

          const SizedBox(height: AppConstants.spacing12),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.35)),
          const SizedBox(height: AppConstants.spacing12),

          // ── Switch 2: Host Processing (THP) Smoothing ─────────────────────
          _buildSwitchRow(
            context: context,
            title: context.l10n.touchThpSmooth,
            subtitle: context.l10n.touchThpSmoothDesc,
            value: thpSmooth,
            onChanged: (v) => onChanged(
              gameMode: gameMode,
              thpSmooth: v,
              sensorBoost: sensorBoost,
            ),
          ),

          const SizedBox(height: AppConstants.spacing12),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.35)),
          const SizedBox(height: AppConstants.spacing12),

          // ── Switch 3: Sensor HAL Priority Boost ───────────────────────────
          _buildSwitchRow(
            context: context,
            title: context.l10n.touchSensorBoost,
            subtitle: context.l10n.touchSensorBoostDesc,
            value: sensorBoost,
            onChanged: (v) => onChanged(
              gameMode: gameMode,
              thpSmooth: thpSmooth,
              sensorBoost: v,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: AppConstants.spacing4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: value ? color : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.spacing8),
        CockpitSwitch(
          value: value,
          activeColor: color,
          semanticLabel: title,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
