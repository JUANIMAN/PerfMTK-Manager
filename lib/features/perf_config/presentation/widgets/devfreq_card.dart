import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/freq_slider.dart';
import 'package:manager/features/perf_config/presentation/widgets/governor_dropdown.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// DRAM DEVFREQ configuration card — governor selection + min/max frequency sliders.
class DevfreqCard extends StatelessWidget {
  final String dvfGovernor;
  final int currentMinFreq;
  final int currentMaxFreq;
  final int dvfsrcTurboQos;
  final List<int> availableFreqs;
  final List<String> availableGovernors;
  final Color color;
  final void Function({String? governor, int? minFreq, int? maxFreq, int? turboQos}) onChanged;

  const DevfreqCard({
    super.key,
    required this.dvfGovernor,
    this.currentMinFreq = 0,
    this.currentMaxFreq = 0,
    this.dvfsrcTurboQos = -1,
    this.availableFreqs = const [],
    required this.availableGovernors,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final govs = availableGovernors.isNotEmpty
        ? availableGovernors
        : const ['simple_ondemand', 'powersave', 'performance', 'userspace'];

    final sortedFreqs = List<int>.from(availableFreqs)..sort();
    final lowestFreq = sortedFreqs.isNotEmpty ? sortedFreqs.first : 0;
    final highestFreq = sortedFreqs.isNotEmpty ? sortedFreqs.last : 0;
    final dramUnit = _inferDramFreqUnit(sortedFreqs);

    final effectiveMin = (currentMinFreq > 0) ? currentMinFreq : lowestFreq;
    final effectiveMax = (currentMaxFreq > 0) ? currentMaxFreq : highestFreq;
    final turboQosOn = dvfsrcTurboQos == 1;

    return SectionCard(
      title: 'DRAM DVFS & DVFSRC',
      icon: Icons.storage_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (availableFreqs.isNotEmpty) ...[
            FreqSlider(
              label: context.l10n.minFreqDram,
              availableFreqs: availableFreqs,
              currentFreq: effectiveMin,
              color: color,
              isKHz: false,
              unit: dramUnit,
              onChanged: (v) => onChanged(
                minFreq: v,
                maxFreq: effectiveMax < v ? v : effectiveMax,
              ),
            ),
            const SizedBox(height: AppConstants.spacing16),
            FreqSlider(
              label: context.l10n.maxFreqDram,
              availableFreqs: availableFreqs,
              currentFreq: effectiveMax,
              color: color,
              isKHz: false,
              unit: dramUnit,
              onChanged: (v) {
                onChanged(
                  minFreq: effectiveMin > v ? v : effectiveMin,
                  maxFreq: v,
                );
              },
            ),
            const SizedBox(height: AppConstants.spacing16),
          ],
          GovernorDropdown(
            label: context.l10n.governor,
            currentValue: dvfGovernor,
            governors: govs,
            color: color,
            onChanged: (v) => onChanged(governor: v),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── DVFSRC Turbo QoS toggle ─────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dvfsrcTurboQosTitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      context.l10n.dvfsrcTurboQosSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: turboQosOn ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: turboQosOn,
                activeColor: color,
                semanticLabel: context.l10n.dvfsrcTurboQosTitle,
                onChanged: (v) => onChanged(turboQos: v ? 1 : 0),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static FreqUnit _inferDramFreqUnit(List<int> sortedFreqs) {
    final maxFreq = sortedFreqs.isNotEmpty ? sortedFreqs.last : 0;
    if (maxFreq >= 50_000_000) return FreqUnit.hz;
    if (maxFreq >= 20_000) return FreqUnit.khz;
    return maxFreq > 0 ? FreqUnit.mhz : FreqUnit.hz;
  }
}
