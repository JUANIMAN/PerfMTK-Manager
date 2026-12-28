import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

/// Segmented capsule rail for picking among discrete options in a bottom sheet.
class SheetSegmentedRail<T> extends StatelessWidget {
  final T selected;
  final List<({T value, String label})> options;
  final ValueChanged<T> onSelected;

  const SheetSegmentedRail({
    super.key,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return RecessedInset(
      radius: 10,
      padding: const EdgeInsets.all(3.5),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(options[i].value);
                },
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: AppConstants.animationFast,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 7.5,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == options[i].value
                        ? pc.accent.withValues(alpha: 0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(7.5),
                    border: Border.all(
                      color: selected == options[i].value
                          ? pc.accent.withValues(alpha: 0.55)
                          : Colors.transparent,
                      width: 1.0,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      options[i].label,
                      style: CockpitMono.style(
                        context,
                        fontSize: 10.5,
                        fontWeight: selected == options[i].value
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: selected == options[i].value
                            ? pc.accent
                            : cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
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
}

/// Machined two-line toggle tile used inside `ProfileSelectionSheet`.
class SheetToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String spec;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  const SheetToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.spec,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return Semantics(
      toggled: active,
      button: true,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(11),
          splashColor: accent.withValues(alpha: 0.10),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
            decoration: BoxDecoration(
              color: active ? accent.withValues(alpha: 0.12) : pc.inset,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: active ? accent : pc.border,
                width: active ? 1.3 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: active ? accent : cs.onSurfaceVariant,
                    ),
                    const Spacer(),
                    if (active) Icon(Icons.check_rounded, size: 15, color: accent),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? cs.onSurface : cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  spec,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared Cancel / Apply (or Done) footer bar for bottom sheets.
class SheetActionFooter extends StatelessWidget {
  final bool hasChanges;
  final VoidCallback onCancel;
  final VoidCallback onCommit;

  const SheetActionFooter({
    super.key,
    required this.hasChanges,
    required this.onCancel,
    required this.onCommit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Material(
              color: pc.panel,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onCancel();
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: pc.border, width: 1.0),
                  ),
                  child: Text(
                    context.l10n.appSheetCancel,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: hasChanges
                ? SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: onCommit,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(context.l10n.appSheetApply),
                    ),
                  )
                : Material(
                    color: pc.panel,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onCommit,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: pc.border, width: 1.0),
                        ),
                        child: Text(
                          context.l10n.done,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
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
}
