import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/settings/presentation/widgets/custom_selection_tile.dart';
import 'package:manager/l10n/l10n.dart';

class ThemeSelectionSheet extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onThemeSelected;

  const ThemeSelectionSheet({
    super.key,
    required this.currentMode,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing20,
          0,
          AppConstants.spacing20,
          AppConstants.spacing20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: pc.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: pc.border, width: 1.0),
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: pc.accent,
                  ),
                ),
                const SizedBox(width: AppConstants.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.selectTheme,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        context.l10n.themeMode,
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing16),
            SelectionTile(
              title: context.l10n.themeSystem,
              subtitle: context.l10n.themeSystemDesc,
              icon: Icons.brightness_auto_rounded,
              iconColor: pc.accent,
              isSelected: currentMode == ThemeMode.system,
              onTap: () => onThemeSelected(ThemeMode.system),
            ),
            SelectionTile(
              title: context.l10n.themeLight,
              subtitle: context.l10n.themeLightDesc,
              icon: Icons.light_mode_rounded,
              iconColor: pc.warm,
              isSelected: currentMode == ThemeMode.light,
              onTap: () => onThemeSelected(ThemeMode.light),
            ),
            SelectionTile(
              title: context.l10n.themeDark,
              subtitle: context.l10n.themeDarkDesc,
              icon: Icons.dark_mode_rounded,
              iconColor: pc.powersavePlus,
              isSelected: currentMode == ThemeMode.dark,
              onTap: () => onThemeSelected(ThemeMode.dark),
            ),
          ],
        ),
      ),
    );
  }
}
