import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/freq_slider.dart';
import 'package:manager/features/perf_config/presentation/widgets/governor_dropdown.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// GPU configuration card — frequency sliders (DVFS min/max or fixed toggle) + governor.
class GpuCard extends StatelessWidget {
  /// −1 internally means "re-enable DVFS" (written as -1 for gpufreqv2
  /// or 0 for legacy gpufreq by the repository). Any other value is a
  /// fixed frequency in **KHz**.
  final int gpuFreq;
  final String gpuGovernor;
  final int? gpuMinFreq;
  final int? gpuMaxFreq;

  /// Available GPU frequencies in KHz, sorted descending.
  final List<int> availableFreqs;
  final List<String> availableGovernors;

  /// False on legacy gpufreq devices where GPU_GOVERNOR="none".
  final bool hasGovernor;

  /// False on legacy gpufreq devices where min/max frequency tuneables are not supported.
  final bool supportsMinMaxFreq;

  /// True when the daemon reports `features.ged_kpi`.
  final bool hasGedKpi;

  /// MediaTek GED KPI enable (-1 = auto/stock, 0 = off, 1 = on).
  final int gedKpiEnable;

  final Color color;

  final void Function({
    int? freq,
    String? governor,
    int? minFreq,
    int? maxFreq,
    int? gedKpiEnable,
  }) onChanged;

  const GpuCard({
    super.key,
    required this.gpuFreq,
    required this.gpuGovernor,
    this.gpuMinFreq,
    this.gpuMaxFreq,
    required this.availableFreqs,
    required this.availableGovernors,
    this.hasGovernor = true,
    this.supportsMinMaxFreq = true,
    this.hasGedKpi = false,
    this.gedKpiEnable = -1,
    required this.color,
    required this.onChanged,
  });

  static int _normalizeTriState(int v) => (v == 0 || v == 1) ? v : -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDvfs = gpuFreq == -1;

    final sortedFreqs = List<int>.from(availableFreqs)..sort();
    final lowestFreq = sortedFreqs.isNotEmpty ? sortedFreqs.first : 0;
    final highestFreq = sortedFreqs.isNotEmpty ? sortedFreqs.last : 0;
    final gpuUnit = _inferGpuFreqUnit(sortedFreqs);

    final effectiveMin = (gpuMinFreq != null && gpuMinFreq! > 0)
        ? gpuMinFreq!
        : lowestFreq;
    final effectiveMax = (gpuMaxFreq != null && gpuMaxFreq! > 0)
        ? gpuMaxFreq!
        : highestFreq;

    return SectionCard(
      title: 'GPU',
      icon: Icons.memory_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── DVFS / Fixed segmented selector ──────────────────────────────
          Text(
            context.l10n.freqMode,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          Row(
            children: [
              Expanded(
                child: _FreqModeOption(
                  icon: Icons.auto_mode_rounded,
                  label: context.l10n.dvfsAuto,
                  selected: isDvfs,
                  color: color,
                  onTap: isDvfs
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onChanged(
                            freq: -1,
                            governor: gpuGovernor,
                            minFreq: gpuMinFreq,
                            maxFreq: gpuMaxFreq,
                            gedKpiEnable: gedKpiEnable,
                          );
                        },
                ),
              ),
              const SizedBox(width: AppConstants.spacing8),
              Expanded(
                child: _FreqModeOption(
                  icon: Icons.lock_clock_rounded,
                  label: context.l10n.fixedFreq,
                  selected: !isDvfs,
                  color: color,
                  onTap: !isDvfs
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onChanged(
                            freq: highestFreq,
                            governor: gpuGovernor,
                            minFreq: gpuMinFreq,
                            maxFreq: gpuMaxFreq,
                            gedKpiEnable: gedKpiEnable,
                          );
                        },
                ),
              ),
            ],
          ),

          // ── Frequency controls (Fixed or DVFS Min/Max) ───────────────────
          AnimatedSize(
            duration: AppConstants.animationNormal,
            curve: Curves.easeOutCubic,
            child: !isDvfs && availableFreqs.isNotEmpty
                ? Column(
                    children: [
                      const SizedBox(height: AppConstants.spacing16),
                      FreqSlider(
                        label: context.l10n.fixedFreq,
                        availableFreqs: availableFreqs,
                        currentFreq: gpuFreq,
                        color: color,
                        isKHz: true,
                        unit: gpuUnit,
                        onChanged: (v) => onChanged(
                          freq: v,
                          governor: gpuGovernor,
                          minFreq: gpuMinFreq,
                          maxFreq: gpuMaxFreq,
                          gedKpiEnable: gedKpiEnable,
                        ),
                      ),
                    ],
                  )
                : (isDvfs && supportsMinMaxFreq && availableFreqs.isNotEmpty)
                    ? Column(
                        children: [
                          const SizedBox(height: AppConstants.spacing16),
                          FreqSlider(
                            label: context.l10n.minFreq,
                            availableFreqs: availableFreqs,
                            currentFreq: effectiveMin,
                            color: color,
                            isKHz: true,
                            unit: gpuUnit,
                            onChanged: (v) {
                              final newMax =
                                  (effectiveMax < v) ? v : effectiveMax;
                              onChanged(
                                freq: -1,
                                governor: gpuGovernor,
                                minFreq: v,
                                maxFreq: newMax,
                                gedKpiEnable: gedKpiEnable,
                              );
                            },
                          ),
                          const SizedBox(height: AppConstants.spacing16),
                          FreqSlider(
                            label: context.l10n.maxFreq,
                            availableFreqs: availableFreqs,
                            currentFreq: effectiveMax,
                            color: color,
                            isKHz: true,
                            unit: gpuUnit,
                            onChanged: (v) {
                              final newMin =
                                  (effectiveMin > v) ? v : effectiveMin;
                              onChanged(
                                freq: -1,
                                governor: gpuGovernor,
                                minFreq: newMin,
                                maxFreq: v,
                                gedKpiEnable: gedKpiEnable,
                              );
                            },
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
          ),

          if (availableGovernors.isNotEmpty && hasGovernor) ...[
            const SizedBox(height: AppConstants.spacing16),
            GovernorDropdown(
              label: context.l10n.governor,
              currentValue: gpuGovernor,
              governors: availableGovernors,
              color: color,
              onChanged: (v) => onChanged(
                freq: gpuFreq,
                governor: v,
                minFreq: gpuMinFreq,
                maxFreq: gpuMaxFreq,
                gedKpiEnable: gedKpiEnable,
              ),
            ),
          ],

          if (hasGedKpi) ...[
            const SizedBox(height: AppConstants.spacing16),
            Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppConstants.spacing8),
            CockpitKernelTitle(
              title: context.l10n.gedKpiTitle,
              kernelKey: 'GED_KPI_ENABLE',
            ),
            const SizedBox(height: AppConstants.spacing4),
            Text(
              context.l10n.gedKpiDesc,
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
              selectedValue: _normalizeTriState(gedKpiEnable),
              color: color,
              onChanged: (v) => onChanged(
                freq: gpuFreq,
                governor: gpuGovernor,
                minFreq: gpuMinFreq,
                maxFreq: gpuMaxFreq,
                gedKpiEnable: v,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static FreqUnit _inferGpuFreqUnit(List<int> sortedFreqs) {
    final maxFreq = sortedFreqs.isNotEmpty ? sortedFreqs.last : 0;
    if (maxFreq >= 50_000_000) return FreqUnit.hz;
    if (maxFreq >= 20_000) return FreqUnit.khz;
    return maxFreq > 0 ? FreqUnit.mhz : FreqUnit.khz;
  }
}

class _FreqModeOption extends StatelessWidget {
  const _FreqModeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : pc.panel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? color : pc.border,
                width: selected ? 1.4 : 1.0,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: selected ? color : cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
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
}
