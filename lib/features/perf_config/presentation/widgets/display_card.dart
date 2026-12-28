import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// Display refresh rate configuration card.
class DisplayCard extends StatelessWidget {
  /// Target display refresh rate (0 = Auto/Dynamic, 60, 90, 120, 144).
  final int refreshRate;

  /// Max display FPS supported by panel (from hardware probe).
  final int maxDisplayFps;

  final Color color;
  final ValueChanged<int> onChanged;

  const DisplayCard({
    super.key,
    required this.refreshRate,
    this.maxDisplayFps = 0,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final maxFps = maxDisplayFps > 0 ? maxDisplayFps : 120;

    final options = <({int value, String label, IconData icon})>[
      (
        value: 0,
        label: context.l10n.refreshRateAuto,
        icon: Icons.auto_mode_rounded,
      ),
      (
        value: 60,
        label: context.l10n.refreshRate60,
        icon: Icons.speed_rounded,
      ),
      if (maxFps >= 90)
        (
          value: 90,
          label: context.l10n.refreshRate90,
          icon: Icons.speed_rounded,
        ),
      if (maxFps >= 120)
        (
          value: 120,
          label: context.l10n.refreshRate120,
          icon: Icons.speed_rounded,
        ),
      if (maxFps >= 144)
        (
          value: 144,
          label: context.l10n.refreshRate144,
          icon: Icons.speed_rounded,
        ),
    ];

    return SectionCard(
      title: context.l10n.displayTitle,
      icon: Icons.smartphone_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.displayRefreshDesc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spacing12),
          CockpitSegmentedRow<int>(
            options: options,
            selectedValue: refreshRate,
            color: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
