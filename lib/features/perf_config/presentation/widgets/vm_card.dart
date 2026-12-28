import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// Virtual Memory (VM), ZRAM, and MGLRU configuration card.
class VmCard extends StatelessWidget {
  final int swappiness;
  final bool mglru;
  final int mglruMinTtlMs;
  final int watermarkScaleFactor;
  final int compactionProactiveness;
  final int vfsCachePressure;
  final int statInterval;
  final Color color;

  final void Function({
    int? swappiness,
    bool? mglru,
    int? mglruMinTtlMs,
    int? watermarkScaleFactor,
    int? compactionProactiveness,
    int? vfsCachePressure,
    int? statInterval,
  }) onChanged;

  const VmCard({
    super.key,
    required this.swappiness,
    required this.mglru,
    required this.mglruMinTtlMs,
    required this.watermarkScaleFactor,
    required this.compactionProactiveness,
    required this.vfsCachePressure,
    required this.statInterval,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SectionCard(
      title: context.l10n.vmTitle,
      icon: Icons.memory_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Swappiness ──────────────────────────────────────────────────
          _buildSlider(
            context: context,
            label: context.l10n.swappiness,
            desc: context.l10n.swappinessDesc,
            value: swappiness,
            min: 0,
            max: 200,
            unit: '',
            onChanged: (v) => onChanged(swappiness: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── MGLRU ───────────────────────────────────────────────────────
          _buildSwitch(
            context: context,
            title: context.l10n.mglru,
            desc: context.l10n.mglruDesc,
            value: mglru,
            onChanged: (v) => onChanged(mglru: v),
          ),
          if (mglru) ...[
            const SizedBox(height: AppConstants.spacing12),
            _buildSlider(
              context: context,
              label: context.l10n.mglruMinTtl,
              desc: context.l10n.mglruMinTtlDesc,
              value: mglruMinTtlMs,
              min: 0,
              max: 3000,
              divisions: 30,
              unit: 'ms',
              onChanged: (v) => onChanged(mglruMinTtlMs: v),
            ),
          ],
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Watermark Scale Factor ──────────────────────────────────────
          _buildSlider(
            context: context,
            label: context.l10n.watermarkScale,
            desc: context.l10n.watermarkScaleDesc,
            value: watermarkScaleFactor,
            min: 10,
            max: 300,
            unit: '',
            onChanged: (v) => onChanged(watermarkScaleFactor: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── VFS Cache Pressure ──────────────────────────────────────────
          _buildSlider(
            context: context,
            label: context.l10n.vfsCachePressure,
            desc: context.l10n.vfsCachePressureDesc,
            value: vfsCachePressure,
            min: 10,
            max: 200,
            divisions: 19,
            unit: '',
            onChanged: (v) => onChanged(vfsCachePressure: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Compaction Proactiveness ────────────────────────────────────
          _buildSlider(
            context: context,
            label: context.l10n.compactionProactiveness,
            desc: context.l10n.compactionProactivenessDesc,
            value: compactionProactiveness,
            min: 0,
            max: 100,
            unit: '%',
            onChanged: (v) => onChanged(compactionProactiveness: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Stat Interval ───────────────────────────────────────────────
          _buildSlider(
            context: context,
            label: context.l10n.statInterval,
            value: statInterval,
            min: 1,
            max: 60,
            unit: 's',
            onChanged: (v) => onChanged(statInterval: v),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required BuildContext context,
    required String title,
    required String desc,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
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
                desc,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: value ? color : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        CockpitSwitch(
          value: value,
          activeColor: color,
          semanticLabel: title,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSlider({
    required BuildContext context,
    required String label,
    String? desc,
    required int value,
    required int min,
    required int max,
    int? divisions,
    required String unit,
    required ValueChanged<int> onChanged,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (desc != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppConstants.spacing8),
            CockpitChip(
              label: '$value$unit',
              backgroundColor: color.withValues(alpha: 0.12),
              borderColor: color.withValues(alpha: 0.40),
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
            value: value.clamp(min, max).toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: divisions,
            onChanged: (v) {
              final nv = v.round();
              if (nv != value && ((nv - min) % 10 == 0 || nv == min || nv == max)) {
                HapticFeedback.selectionClick();
              }
              onChanged(nv);
            },
          ),
        ),
      ],
    );
  }
}
