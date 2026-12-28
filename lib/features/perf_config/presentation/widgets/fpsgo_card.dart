import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// FPSGO configuration card — FORCE_ONOFF, FSTB quantile, rescue, and down-throttle.
class FpsgoCard extends StatelessWidget {
  /// 0 = off, 1 = on, 2 = free.
  final int forceOnOff;

  /// -1 = auto/native, 0 = disabled, 1 = enabled.
  final int rescueEnable;

  /// -1 = auto/native, 0 = disabled, 1 = enabled.
  final int ultraRescue;

  /// 0 = standard, 1 = down-throttle suppressed.
  final int downThrottle;

  /// FSTB Quantile pacing (50=Median, 95=P95 Smooth, 99=P99 Ultra).
  final int fstbTuneQuantile;

  final Color color;

  final void Function({
    required int forceOnOff,
    required int rescueEnable,
    required int ultraRescue,
    required int downThrottle,
    int? fstbTuneQuantile,
  }) onChanged;

  const FpsgoCard({
    super.key,
    required this.forceOnOff,
    this.rescueEnable = -1,
    this.ultraRescue = -1,
    this.downThrottle = 0,
    this.fstbTuneQuantile = 50,
    required this.color,
    required this.onChanged,
  });

  static int _normalizeTriState(int v) => v < 0 ? -1 : (v > 0 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final normRescue = _normalizeTriState(rescueEnable);
    final normUltra = _normalizeTriState(ultraRescue);
    final downThrottleOn = downThrottle == 1;

    return SectionCard(
      title: 'FPSGO',
      icon: Icons.speed_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── FORCE_ONOFF ──────────────────────────────────────────────────
          CockpitKernelTitle(
            title: context.l10n.forceOnOff,
            kernelKey: 'FORCE_ONOFF',
          ),
          const SizedBox(height: AppConstants.spacing8),
          CockpitSegmentedRow<int>(
            options: [
              (
                value: 0,
                label: context.l10n.offOption,
                icon: Icons.block_rounded,
              ),
              (
                value: 1,
                label: context.l10n.onOption,
                icon: Icons.check_circle_rounded,
              ),
              (
                value: 2,
                label: context.l10n.freeOption,
                icon: Icons.auto_mode_rounded,
              ),
            ],
            selectedValue: forceOnOff,
            color: color,
            onChanged: (v) => onChanged(
              forceOnOff: v,
              rescueEnable: rescueEnable,
              ultraRescue: ultraRescue,
              downThrottle: downThrottle,
              fstbTuneQuantile: fstbTuneQuantile,
            ),
          ),

          const SizedBox(height: AppConstants.spacing20),

          // ── FSTB_TUNE_QUANTILE ───────────────────────────────────────────
          CockpitKernelTitle(
            title: context.l10n.fstbTuneQuantileTitle,
            kernelKey: 'FSTB_TUNE_QUANTILE',
          ),
          const SizedBox(height: AppConstants.spacing4),
          Text(
            context.l10n.fstbTuneQuantileSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.75),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          CockpitSegmentedRow<int>(
            options: [
              (
                value: 50,
                label: context.l10n.quantileP50,
                icon: Icons.graphic_eq_rounded,
              ),
              (
                value: 95,
                label: context.l10n.quantileP95,
                icon: Icons.auto_graph_rounded,
              ),
              (
                value: 99,
                label: context.l10n.quantileP99,
                icon: Icons.rocket_launch_rounded,
              ),
            ],
            selectedValue: fstbTuneQuantile,
            color: color,
            onChanged: (v) => onChanged(
              forceOnOff: forceOnOff,
              rescueEnable: rescueEnable,
              ultraRescue: ultraRescue,
              downThrottle: downThrottle,
              fstbTuneQuantile: v,
            ),
          ),

          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── RESCUE_ENABLE (Tri-state: Auto=-1 / Off=0 / On=1) ────────────
          CockpitKernelTitle(
            title: context.l10n.rescueEnable,
            kernelKey: 'RESCUE_ENABLE',
          ),
          const SizedBox(height: AppConstants.spacing4),
          Text(
            context.l10n.rescueEnableDesc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          CockpitSegmentedRow<int>(
            options: [
              (
                value: -1,
                label: context.l10n.fpsgoAutoOption,
                icon: Icons.auto_mode_rounded,
              ),
              (
                value: 0,
                label: context.l10n.offOption,
                icon: Icons.block_rounded,
              ),
              (
                value: 1,
                label: context.l10n.onOption,
                icon: Icons.check_circle_rounded,
              ),
            ],
            selectedValue: normRescue,
            color: color,
            onChanged: (v) => onChanged(
              forceOnOff: forceOnOff,
              rescueEnable: v,
              ultraRescue: ultraRescue,
              downThrottle: downThrottle,
              fstbTuneQuantile: fstbTuneQuantile,
            ),
          ),

          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── ULTRA_RESCUE (Tri-state: Auto=-1 / Off=0 / On=1) ─────────────
          CockpitKernelTitle(
            title: context.l10n.ultraRescue,
            kernelKey: 'ULTRA_RESCUE',
          ),
          const SizedBox(height: AppConstants.spacing4),
          Text(
            context.l10n.ultraRescueDesc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          CockpitSegmentedRow<int>(
            options: [
              (
                value: -1,
                label: context.l10n.fpsgoAutoOption,
                icon: Icons.auto_mode_rounded,
              ),
              (
                value: 0,
                label: context.l10n.offOption,
                icon: Icons.block_rounded,
              ),
              (
                value: 1,
                label: context.l10n.onOption,
                icon: Icons.check_circle_rounded,
              ),
            ],
            selectedValue: normUltra,
            color: color,
            onChanged: (v) => onChanged(
              forceOnOff: forceOnOff,
              rescueEnable: rescueEnable,
              ultraRescue: v,
              downThrottle: downThrottle,
              fstbTuneQuantile: fstbTuneQuantile,
            ),
          ),

          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── DOWN_THROTTLE toggle ─────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CockpitKernelTitle(
                      title: context.l10n.downThrottle,
                      kernelKey: 'DOWN_THROTTLE',
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      context.l10n.downThrottleDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: downThrottleOn ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: downThrottleOn,
                activeColor: color,
                semanticLabel: context.l10n.downThrottle,
                onChanged: (v) {
                  onChanged(
                    forceOnOff: forceOnOff,
                    rescueEnable: rescueEnable,
                    ultraRescue: ultraRescue,
                    downThrottle: v ? 1 : 0,
                    fstbTuneQuantile: fstbTuneQuantile,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
