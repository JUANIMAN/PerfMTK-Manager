import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 segmented filter track matching Config's `ProfileTabBar`.
class AppFilterChipsBar extends StatelessWidget {
  final AppFilterType selectedFilter;
  final bool includeSystemApps;
  final bool isLoading;
  final int? totalCount;
  final int? configuredCount;
  final int? notConfiguredCount;
  final ValueChanged<AppFilterType> onFilterSelected;
  final ValueChanged<bool> onToggleSystemApps;
  final bool showSystemToggle;
  final EdgeInsetsGeometry? padding;

  const AppFilterChipsBar({
    super.key,
    required this.selectedFilter,
    required this.includeSystemApps,
    required this.isLoading,
    required this.onFilterSelected,
    required this.onToggleSystemApps,
    this.showSystemToggle = true,
    this.padding,
    this.totalCount,
    this.configuredCount,
    this.notConfiguredCount,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return Padding(
      padding:
          padding ??
          const EdgeInsets.fromLTRB(
            AppConstants.spacing16,
            2,
            AppConstants.spacing16,
            AppConstants.spacing8,
          ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: pc.panel,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: pc.border, width: 1.0),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSegment(
                      context,
                      AppFilterType.all,
                      context.l10n.allApps,
                      totalCount,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: _buildSegment(
                      context,
                      AppFilterType.configured,
                      context.l10n.configuredApps,
                      configuredCount,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: _buildSegment(
                      context,
                      AppFilterType.notConfigured,
                      context.l10n.notConfiguredApps,
                      notConfiguredCount,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showSystemToggle) ...[
            const SizedBox(width: AppConstants.spacing6),
            Tooltip(
              message: context.l10n.includeSystemApps,
              child: AnimatedContainer(
                duration: AppConstants.animationFast,
                decoration: BoxDecoration(
                  color: includeSystemApps
                      ? pc.accent.withValues(alpha: 0.12)
                      : pc.panel,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: includeSystemApps ? pc.accent : pc.border,
                    width: 1.0,
                  ),
                ),
                child: IgnorePointer(
                  ignoring: isLoading,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onToggleSystemApps(!includeSystemApps);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        Icons.security_rounded,
                        size: 16,
                        color: includeSystemApps
                            ? pc.accent
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    AppFilterType filterType,
    String label,
    int? count,
  ) {
    final isSelected = selectedFilter == filterType;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final fgSelected =
        ThemeData.estimateBrightnessForColor(pc.accent) == Brightness.dark
            ? Colors.white
            : const Color(0xFF121215);
    final fg = isSelected ? fgSelected : cs.onSurfaceVariant;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onFilterSelected(filterType);
      },
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? pc.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? fgSelected.withValues(alpha: 0.18)
                        : pc.inset,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    count.toString(),
                    style: CockpitMono.style(
                      context,
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
