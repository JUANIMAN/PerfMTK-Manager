import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/freq_slider.dart';
import 'package:manager/features/perf_config/presentation/widgets/governor_dropdown.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// Returns the cluster icon for a given policy index.
IconData _clusterIcon(int policyIndex) {
  const icons = [
    Icons.memory_rounded,             // Little
    Icons.developer_board_rounded,    // Mid
    Icons.star_rounded,               // Prime
  ];
  return icons[policyIndex.clamp(0, icons.length - 1)];
}

/// One collapsible card for a CPU frequency policy cluster.
///
/// Exposes min/max frequency sliders, a governor dropdown, and an
/// online-cores stepper.  All changes are reported through [onChanged].
class CpuPolicyCard extends StatelessWidget {
  /// Hardware description for this cluster.
  final CpuPolicy policy;

  /// Index in the policies list (0 = Little, 1 = Mid, 2 = Prime).
  final int policyIndex;

  // ── Current values ────────────────────────────────────────────────────────
  final int currentMinFreq;
  final int currentMaxFreq;
  final String currentGovernor;
  final int onlineCores;
  final int totalCores;

  final void Function({
    required int minFreq,
    required int maxFreq,
    required String governor,
    required int onlineCores,
  }) onChanged;

  const CpuPolicyCard({
    super.key,
    required this.policy,
    required this.policyIndex,
    required this.currentMinFreq,
    required this.currentMaxFreq,
    required this.currentGovernor,
    required this.onlineCores,
    required this.totalCores,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = context.perfColors.cluster(policyIndex);
    final icon = _clusterIcon(policyIndex);

    return SectionCard(
      title: '${policy.clusterName} · ${policy.cpuLabel}',
      icon: icon,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Frequency sliders ────────────────────────────────────────────
          FreqSlider(
            label: context.l10n.minFreq,
            availableFreqs: policy.freqs,
            currentFreq: currentMinFreq,
            color: color,
            onChanged: (v) => _emit(minFreq: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          FreqSlider(
            label: context.l10n.maxFreq,
            availableFreqs: policy.freqs,
            currentFreq: currentMaxFreq,
            color: color,
            onChanged: (v) => _emit(maxFreq: v),
          ),
          const SizedBox(height: AppConstants.spacing16),

          // ── Governor ─────────────────────────────────────────────────────
          if (policy.governors.isNotEmpty)
            GovernorDropdown(
              label: context.l10n.governor,
              currentValue: currentGovernor,
              governors: policy.governors,
              color: color,
              onChanged: (v) => _emit(governor: v),
            ),

          const SizedBox(height: AppConstants.spacing16),

          // ── Online cores stepper ─────────────────────────────────────────
          _CoresStepper(
            label: context.l10n.onlineCores,
            totalCores: totalCores,
            currentOnline: onlineCores,
            color: color,
            onChanged: (v) => _emit(online: v),
          ),
        ],
      ),
    );
  }

  void _emit({
    int? minFreq,
    int? maxFreq,
    String? governor,
    int? online,
  }) {
    onChanged(
      minFreq: minFreq ?? currentMinFreq,
      maxFreq: maxFreq ?? currentMaxFreq,
      governor: governor ?? currentGovernor,
      onlineCores: online ?? onlineCores,
    );
  }
}

// ── Cores stepper ─────────────────────────────────────────────────────────────

class _CoresStepper extends StatelessWidget {
  final String label;
  final int totalCores;
  final int currentOnline;
  final Color color;
  final ValueChanged<int> onChanged;

  const _CoresStepper({
    required this.label,
    required this.totalCores,
    required this.currentOnline,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            CockpitChip(
              label: '$currentOnline/$totalCores',
              backgroundColor: color.withValues(alpha: 0.14),
              borderColor: color.withValues(alpha: 0.40),
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              radius: 7,
              fontSize: 11,
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(totalCores, (i) {
            final active = i < currentOnline;
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (currentOnline == i + 1) {
                    onChanged(i);
                  } else {
                    onChanged(i + 1);
                  }
                },
                borderRadius: BorderRadius.circular(8),
                splashColor: color.withValues(alpha: 0.16),
                highlightColor: color.withValues(alpha: 0.06),
                child: AnimatedContainer(
                  duration: AppConstants.animationFast,
                  curve: Curves.easeOutCubic,
                  width: 36,
                  height: 32,
                  decoration: BoxDecoration(
                    color: active ? color : pc.inset,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active ? color : pc.border,
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: CockpitMono.style(
                        context,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: active
                            ? Colors.white
                            : cs.onSurfaceVariant.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
