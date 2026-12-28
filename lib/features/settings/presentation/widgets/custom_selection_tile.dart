import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';

/// V3 machined selection tile used in theme, language, and screen-off pickers.
class SelectionTile extends StatelessWidget {
  final IconData? icon;
  final String? iconText;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const SelectionTile({
    super.key,
    this.icon,
    this.iconText,
    this.iconColor,
    required this.title,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final accent = iconColor ?? pc.accent;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacing8),
      child: Material(
        color: isSelected ? accent.withValues(alpha: 0.10) : pc.inset,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.spacing12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? accent : pc.border,
                width: isSelected ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                if (icon != null || iconText != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (isSelected ? accent : cs.onSurfaceVariant)
                          .withValues(alpha: isSelected ? 0.16 : 0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: pc.border, width: 1.0),
                    ),
                    child: Center(
                      child: icon != null
                          ? Icon(
                              icon,
                              size: 19,
                              color: isSelected ? accent : cs.onSurfaceVariant,
                            )
                          : Text(
                              iconText!,
                              style: CockpitMono.style(
                                context,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? accent
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacing12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? accent : cs.onSurface,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.spacing10),
                if (isSelected)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: pc.border, width: 1.3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
