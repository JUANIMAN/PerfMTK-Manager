import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/app/shell/nav_tab.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Machined Floating Navigation Dock — solid machined surface with top specular
/// highlight lip, hairline border, and expanding active destination pill.
class FloatingNavBar extends ConsumerWidget {
  const FloatingNavBar({super.key});

  static const double _height = 58;
  static const double _radius = 22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pc = context.perfColors;
    final isDark = context.isDarkMode;
    final tabs = ref.watch(visibleNavTabsProvider);
    final selected = ref.watch(effectiveNavTabProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing16,
          0,
          AppConstants.spacing16,
          AppConstants.spacing10,
        ),
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            color: pc.glassFill,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: pc.glassBorder, width: 1.0),
            boxShadow: isDark
                ? const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 20,
                      offset: Offset(0, 6),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x120F0F14),
                      blurRadius: 16,
                      offset: Offset(0, 5),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius - 1),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 1.0,
                  child: ColoredBox(color: pc.specularLip),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const activeFlex = 17.0;
                      const idleFlex = 9.0;
                      final totalFlex = tabs.isEmpty
                          ? 1.0
                          : activeFlex + (tabs.length - 1) * idleFlex;
                      var usedWidth = 0.0;

                      return Row(
                        children: [
                          for (var i = 0; i < tabs.length; i++)
                            Builder(
                              builder: (context) {
                                final tab = tabs[i];
                                final isSelected = tab == selected;
                                final targetWidth = i == tabs.length - 1
                                    ? (constraints.maxWidth - usedWidth)
                                        .clamp(0.0, constraints.maxWidth)
                                    : (constraints.maxWidth *
                                            (isSelected
                                                ? activeFlex
                                                : idleFlex) /
                                            totalFlex)
                                        .floorToDouble();
                                usedWidth += targetWidth;

                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  width: targetWidth,
                                  height: double.infinity,
                                  child: _NavItem(
                                    tab: tab,
                                    isSelected: isSelected,
                                    onTap: () {
                                      if (isSelected) return;
                                      HapticFeedback.lightImpact();
                                      ref
                                          .read(selectedNavTabProvider.notifier)
                                          .select(tab);
                                    },
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    },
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final NavTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final accent = pc.accent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        curve: Curves.easeOutCubic,
        height: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 10 : 6),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: 0.13)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? tab.selectedIcon : tab.unselectedIcon,
              color: isSelected ? accent : pc.navIdle,
              size: 18,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Flexible(
                child: AnimatedOpacity(
                  opacity: isSelected ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    tab.label(context.l10n),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
