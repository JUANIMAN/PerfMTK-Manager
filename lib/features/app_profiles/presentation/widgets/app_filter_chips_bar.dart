import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 rectangular-rounded machined filter strip without glow blurs.
class AppFilterChipsBar extends StatelessWidget {
  final AppFilterType selectedFilter;
  final bool includeSystemApps;
  final bool isLoading;
  final int? totalCount;
  final int? configuredCount;
  final int? notConfiguredCount;
  final ValueChanged<AppFilterType> onFilterSelected;
  final ValueChanged<bool> onToggleSystemApps;

  const AppFilterChipsBar({
    super.key,
    required this.selectedFilter,
    required this.includeSystemApps,
    required this.isLoading,
    required this.onFilterSelected,
    required this.onToggleSystemApps,
    this.totalCount,
    this.configuredCount,
    this.notConfiguredCount,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        2,
        AppConstants.spacing16,
        AppConstants.spacing8,
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildFilterChip(
                    context,
                    AppFilterType.all,
                    context.l10n.allApps,
                    Icons.apps_rounded,
                    totalCount,
                  ),
                  const SizedBox(width: AppConstants.spacing6),
                  _buildFilterChip(
                    context,
                    AppFilterType.configured,
                    context.l10n.configuredApps,
                    Icons.check_circle_outline_rounded,
                    configuredCount,
                  ),
                  const SizedBox(width: AppConstants.spacing6),
                  _buildFilterChip(
                    context,
                    AppFilterType.notConfigured,
                    context.l10n.notConfiguredApps,
                    Icons.pending_outlined,
                    notConfiguredCount,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacing8),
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
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    AppFilterType filterType,
    String label,
    IconData icon,
    int? count,
  ) {
    final isSelected = selectedFilter == filterType;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = pc.accent;

    return GestureDetector(
      onTap: () {
        onFilterSelected(filterType);
        HapticFeedback.selectionClick();
      },
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.12)
              : pc.panel,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? color : pc.border,
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13.5,
              color: isSelected ? color : cs.onSurfaceVariant,
            ),
            const SizedBox(width: AppConstants.spacing6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected ? color : cs.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5.5,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.18)
                      : pc.inset,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  count.toString(),
                  style: CockpitMono.style(
                    context,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? color : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
