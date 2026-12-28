import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// MediaTek Game Turbo (GBE) card — frame forecasting & thermal headroom
class GbeCard extends StatelessWidget {
  final int gbeEnable;
  final int gbeThrmHdrm;
  final Color color;
  final void Function(int enable, int thrmHdrm) onChanged;

  const GbeCard({
    super.key,
    required this.gbeEnable,
    required this.gbeThrmHdrm,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isEnabled = gbeEnable == 1;

    return SectionCard(
      title: context.l10n.gbeTitle,
      icon: Icons.sports_esports_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.gbeEnable,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      isEnabled
                          ? context.l10n.gbeActiveDesc
                          : context.l10n.gbeInactiveDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isEnabled ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: isEnabled,
                activeColor: color,
                semanticLabel: context.l10n.gbeTitle,
                onChanged: (v) => onChanged(v ? 1 : 0, gbeThrmHdrm),
              ),
            ],
          ),
          if (isEnabled) ...[
            const SizedBox(height: AppConstants.spacing16),
            Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppConstants.spacing8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CockpitKernelTitle(
                  title: context.l10n.gbeThermalHeadroom,
                  kernelKey: 'GBE_THRM_HDRM',
                ),
                CockpitChip(
                  label: '$gbeThrmHdrm',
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
              ),
              child: Slider(
                value: gbeThrmHdrm.toDouble().clamp(0, 50),
                min: 0,
                max: 50,
                divisions: 50,
                onChanged: (v) => onChanged(gbeEnable, v.round()),
              ),
            ),
          ],
        ],
      ),
    );
  }
}