import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';

/// V3 machined anchored dropdown selector for choosing a kernel governor.
class GovernorDropdown extends StatelessWidget {
  final String label;
  final String currentValue;
  final List<String> governors;
  final Color color;
  final ValueChanged<String> onChanged;

  const GovernorDropdown({
    super.key,
    required this.label,
    required this.currentValue,
    required this.governors,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (governors.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    // Make sure currentValue is in the list; fall back to first item
    final safeValue =
        governors.contains(currentValue) ? currentValue : governors.first;
    final canSelect = governors.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.spacing6),
        Builder(
          builder: (triggerContext) => Semantics(
            button: canSelect,
            label: '$label: $safeValue',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: canSelect
                    ? () => _openAnchoredMenu(triggerContext, safeValue)
                    : null,
                borderRadius: BorderRadius.circular(12),
                splashColor: color.withValues(alpha: 0.12),
                highlightColor: color.withValues(alpha: 0.05),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacing12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: canSelect
                          ? color.withValues(alpha: 0.35)
                          : pc.border,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          safeValue,
                          style: CockpitMono.style(
                            context,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (canSelect) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: color,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAnchoredMenu(
    BuildContext triggerContext,
    String safeValue,
  ) async {
    unawaited(HapticFeedback.lightImpact());
    final pc = triggerContext.perfColors;
    final cs = Theme.of(triggerContext).colorScheme;
    final box = triggerContext.findRenderObject() as RenderBox;
    final overlay =
        Navigator.of(triggerContext).overlay!.context.findRenderObject()
            as RenderBox;
    final offset = box.localToGlobal(Offset.zero, ancestor: overlay);

    final position = RelativeRect.fromLTRB(
      offset.dx,
      offset.dy + box.size.height + 6,
      overlay.size.width - offset.dx - box.size.width,
      0,
    );

    final selected = await showMenu<String>(
      context: triggerContext,
      position: position,
      constraints: BoxConstraints(
        minWidth: box.size.width,
        maxWidth: box.size.width,
        maxHeight: 280,
      ),
      color: pc.panel,
      elevation: 8,
      surfaceTintColor: Colors.transparent,
      menuPadding: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: pc.border, width: 1.0),
      ),
      items: [
        for (final gov in governors)
          PopupMenuItem<String>(
            value: gov,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Builder(
              builder: (itemContext) {
                final isSelected = gov == safeValue;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.11)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3.5,
                        height: 14,
                        decoration: BoxDecoration(
                          color: isSelected ? color : pc.track,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          gov,
                          style: CockpitMono.style(
                            itemContext,
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected ? color : cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: color,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );

    if (selected != null && selected != safeValue) {
      unawaited(HapticFeedback.selectionClick());
      onChanged(selected);
    }
  }
}
