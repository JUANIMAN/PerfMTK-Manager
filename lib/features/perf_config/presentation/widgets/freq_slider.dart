import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';

/// Explicit unit for raw integer frequencies passed to [formatFreq] / [FreqSlider].
enum FreqUnit {
  hz,
  khz,
  mhz,
}

/// Formats a frequency value for display.
///
/// When [unit] is provided it takes precedence over [isKHz].
/// Otherwise [isKHz] selects [FreqUnit.khz] (CPU/GPU) or [FreqUnit.hz] (DVF/UFS).
String formatFreq(int value, {bool isKHz = true, FreqUnit? unit}) {
  final effectiveUnit = unit ?? (isKHz ? FreqUnit.khz : FreqUnit.hz);
  final double mhz = switch (effectiveUnit) {
    FreqUnit.hz => value / 1_000_000.0,
    FreqUnit.khz => value / 1000.0,
    FreqUnit.mhz => value.toDouble(),
  };

  if (mhz >= 1000) {
    final ghz = mhz / 1000.0;
    // Show one decimal only when non-integer
    return '${ghz % 1 == 0 ? ghz.toInt() : ghz.toStringAsFixed(1)} GHz';
  }
  if (mhz < 100 && mhz % 1 != 0) {
    return '${mhz.toStringAsFixed(1)} MHz';
  }
  return '${mhz.round()} MHz';
}

/// A discrete frequency slider that snaps to values from [availableFreqs].
///
/// [availableFreqs] should be sorted **descending** (as stored in
/// device.conf).  The slider internally presents them in ascending order
/// so that dragging right = higher frequency.
class FreqSlider extends StatelessWidget {
  /// Label shown above the slider (e.g. "Min Frequency").
  final String label;

  /// Full list of valid frequencies (sorted descending), from device.conf.
  final List<int> availableFreqs;

  /// Currently selected frequency.
  final int currentFreq;

  /// Accent colour for the filled track and value label.
  final Color color;

  /// True if values are in KHz (CPU), false if in Hz (GPU/DVF/UFS).
  final bool isKHz;

  /// Optional explicit unit override (takes precedence over [isKHz]).
  final FreqUnit? unit;

  final ValueChanged<int> onChanged;

  const FreqSlider({
    super.key,
    required this.label,
    required this.availableFreqs,
    required this.currentFreq,
    required this.color,
    required this.onChanged,
    this.isKHz = true,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (availableFreqs.isEmpty) return const SizedBox.shrink();

    // Always sort ascending internally so left = min, right = max
    final ascending = List<int>.from(availableFreqs)..sort();
    final maxIdx = ascending.length - 1;

    // Find the closest index for currentFreq
    int currentIdx = ascending.indexOf(currentFreq);
    if (currentIdx < 0) {
      // Snap to nearest
      currentIdx = 0;
      int minDiff = (ascending[0] - currentFreq).abs();
      for (int i = 1; i < ascending.length; i++) {
        final diff = (ascending[i] - currentFreq).abs();
        if (diff < minDiff) {
          minDiff = diff;
          currentIdx = i;
        }
      }
    }

    final minLabel = formatFreq(ascending.first, isKHz: isKHz, unit: unit);
    final maxLabel = formatFreq(ascending.last, isKHz: isKHz, unit: unit);
    final currentLabel = formatFreq(
      ascending[currentIdx],
      isKHz: isKHz,
      unit: unit,
    );
    final pc = context.perfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label row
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
              label: currentLabel,
              backgroundColor: color.withValues(alpha: 0.12),
              borderColor: color.withValues(alpha: 0.40),
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              radius: 7,
              fontSize: 11,
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing4),

        // Slider (inherits HwFaderThumbShape from ThemeData.sliderTheme)
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            inactiveTrackColor: pc.track,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.16),
          ),
          child: Slider(
            value: currentIdx.toDouble(),
            min: 0,
            max: maxIdx.toDouble(),
            divisions: maxIdx,
            onChanged: (v) {
              final idx = v.round().clamp(0, maxIdx);
              if (idx != currentIdx) {
                HapticFeedback.selectionClick();
              }
              onChanged(ascending[idx]);
            },
          ),
        ),

        // Min / Max ruler tick labels
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacing6,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '| $minLabel',
                style: CockpitMono.style(
                  context,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              Text(
                '| $maxLabel',
                style: CockpitMono.style(
                  context,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
