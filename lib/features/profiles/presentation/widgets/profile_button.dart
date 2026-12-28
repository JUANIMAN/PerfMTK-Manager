import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';

/// V3 Machined Drive-Mode Tile with dynamic corner radius (18 when active,
/// 12 when idle), top LED bar strip, and crisp uppercase mono tag.
class ProfileButton extends StatefulWidget {
  final ProfileType profile;
  final bool isSelected;
  final String? subtitle;
  final VoidCallback onTap;

  const ProfileButton({
    super.key,
    required this.profile,
    required this.isSelected,
    this.subtitle,
    required this.onTap,
  });

  @override
  State<ProfileButton> createState() => _ProfileButtonState();
}

class _ProfileButtonState extends State<ProfileButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, widget.profile);

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: ProfileUtils.nameFor(context, widget.profile),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutQuad,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) {
              if (!widget.isSelected) {
                setState(() => _isPressed = true);
              }
            },
            onTapUp: (_) {
              if (_isPressed) {
                setState(() => _isPressed = false);
              }
            },
            onTapCancel: () {
              if (_isPressed) {
                setState(() => _isPressed = false);
              }
            },
            onTap: widget.isSelected
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    widget.onTap();
                  },
            borderRadius: BorderRadius.circular(widget.isSelected ? 18 : 12),
            splashColor: color.withValues(alpha: 0.12),
            highlightColor: color.withValues(alpha: 0.05),
            child: AnimatedContainer(
              duration: AppConstants.animationFast,
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 78),
              padding: const EdgeInsets.all(AppConstants.spacing12),
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? color.withValues(alpha: 0.09)
                    : pc.panel,
                borderRadius:
                    BorderRadius.circular(widget.isSelected ? 18 : 12),
                border: Border.all(
                  color: widget.isSelected ? color : pc.border,
                  width: widget.isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AnimatedContainer(
                        duration: AppConstants.animationFast,
                        width: 22,
                        height: 4,
                        decoration: BoxDecoration(
                          color: widget.isSelected ? color : pc.track,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          ProfileUtils.tagFor(context, widget.profile)
                              .toUpperCase(),
                          style: CockpitMono.style(
                            context,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: widget.isSelected
                                ? color
                                : cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ProfileUtils.cardNameFor(context, widget.profile),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle ??
                            ProfileUtils.cardSubtitleFor(
                              context,
                              widget.profile,
                            ),
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
