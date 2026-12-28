import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/governor_dropdown.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// UFS storage configuration card — governor, clock scaling, clock gating, and WriteBooster.
class UfsCard extends StatelessWidget {
  final String ufsGovernor;

  /// 0 = max clock locked (clkscale_enable=0), 1 = dynamic clock scaling enabled.
  final int ufsClkEnable;

  /// 0 = clock gating disabled, 1 = enabled, -1 = auto.
  final int clkgateEnable;

  /// Idle clock gating delay in ms (-1 = auto).
  final int clkgateDelayMs;

  /// 1 = WriteBooster enabled, 0 = disabled, -1 = auto.
  final int writeBooster;

  final List<String> availableGovernors;
  final Color color;

  final void Function({
    String? governor,
    int? clkEnable,
    int? clkgateEnable,
    int? clkgateDelayMs,
    int? writeBooster,
  }) onChanged;

  const UfsCard({
    super.key,
    required this.ufsGovernor,
    required this.ufsClkEnable,
    this.clkgateEnable = -1,
    this.clkgateDelayMs = -1,
    this.writeBooster = -1,
    required this.availableGovernors,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dynamicScalingOn = ufsClkEnable == 1;
    final clkGateOn = clkgateEnable == 1;
    final wbOn = writeBooster != 0;
    final effectiveDelayMs = clkgateDelayMs >= 5 ? clkgateDelayMs : 20;

    return SectionCard(
      title: 'UFS Storage',
      icon: Icons.sim_card_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (availableGovernors.isNotEmpty) ...[
            GovernorDropdown(
              label: context.l10n.governor,
              currentValue: ufsGovernor,
              governors: availableGovernors,
              color: color,
              onChanged: (v) => onChanged(governor: v),
            ),
            const SizedBox(height: AppConstants.spacing16),
          ],

          // ── UFS_CLK_ENABLE (Dynamic Clock Scaling) ───────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CockpitKernelTitle(
                      title: context.l10n.ufsClkScaleTitle,
                      kernelKey: 'UFS_CLK_ENABLE',
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      dynamicScalingOn
                          ? context.l10n.ufsClkScaleDynamicDesc
                          : context.l10n.ufsClkScaleMaxDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: !dynamicScalingOn ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: dynamicScalingOn,
                activeColor: color,
                semanticLabel: context.l10n.ufsClkScaleTitle,
                onChanged: (v) => onChanged(clkEnable: v ? 1 : 0),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── CLKGATE_ENABLE & CLKGATE_DELAY_MS ────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CockpitKernelTitle(
                      title: context.l10n.ufsClkGateTitle,
                      kernelKey: 'CLKGATE_ENABLE',
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      clkGateOn
                          ? context.l10n.ufsClkGateEnabledDesc
                          : context.l10n.ufsClkGateDisabledDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: !clkGateOn ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: clkGateOn,
                activeColor: color,
                semanticLabel: context.l10n.ufsClkGateTitle,
                onChanged: (v) => onChanged(clkgateEnable: v ? 1 : 0),
              ),
            ],
          ),
          if (clkGateOn) ...[
            const SizedBox(height: AppConstants.spacing12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CockpitKernelTitle(
                  title: context.l10n.ufsClkGateDelayTitle,
                  kernelKey: 'CLKGATE_DELAY_MS',
                ),
                CockpitChip(
                  label: '$effectiveDelayMs ms',
                  backgroundColor: color.withValues(alpha: 0.12),
                  borderColor: color.withValues(alpha: 0.40),
                  foregroundColor: color,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  radius: 7,
                  fontSize: 11,
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                thumbColor: color,
                inactiveTrackColor: context.perfColors.track,
                overlayColor: color.withValues(alpha: 0.15),
              ),
              child: Slider(
                value: effectiveDelayMs.clamp(5, 100).toDouble(),
                min: 5,
                max: 100,
                divisions: 19,
                onChanged: (v) {
                  final ms = v.round();
                  if (ms != effectiveDelayMs) {
                    HapticFeedback.selectionClick();
                  }
                  onChanged(clkgateDelayMs: ms);
                },
              ),
            ),
          ],

          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── WRITE_BOOSTER ────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CockpitKernelTitle(
                      title: context.l10n.ufsWriteBoosterTitle,
                      kernelKey: 'WRITE_BOOSTER',
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      context.l10n.ufsWriteBoosterDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: wbOn ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: wbOn,
                activeColor: color,
                semanticLabel: context.l10n.ufsWriteBoosterTitle,
                onChanged: (v) => onChanged(writeBooster: v ? 1 : 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
