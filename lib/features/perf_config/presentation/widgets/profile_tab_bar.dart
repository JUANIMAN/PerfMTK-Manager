import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';

/// V3 machined segmented target selector for editing hardware profile configs.
class ProfileTabBar extends StatelessWidget {
  final TabController controller;
  const ProfileTabBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;

    return Container(
      width: double.infinity,
      height: 46,
      decoration: BoxDecoration(
        color: pc.panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: pc.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: controller,
        onTap: (_) => HapticFeedback.selectionClick(),
        isScrollable: false,
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
        indicator: const BoxDecoration(),
        dividerColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        tabs: ProfileType.values.map((p) {
          final color = ProfileUtils.colorForContext(context, p);
          final icon = ProfileUtils.iconFor(p);
          return Tab(
            height: 38,
            child: TabChip(
              icon: icon,
              label: ProfileUtils.shortNameFor(context, p),
              color: color,
              controller: controller,
              index: ProfileType.values.indexOf(p),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TabChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final TabController controller;
  final int index;

  const TabChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.controller,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final selected = controller.index == index;
        final fgSelected =
            ThemeData.estimateBrightnessForColor(color) == Brightness.dark
                ? Colors.white
                : const Color(0xFF121215);

        return AnimatedContainer(
          duration: AppConstants.animationFast,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 13.5,
                  color: selected ? fgSelected : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? fgSelected : cs.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
