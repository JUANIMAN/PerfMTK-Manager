import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/routes.dart';
import 'package:manager/app/shell/nav_tab.dart';
import 'package:manager/core/app_info.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/presentation/system_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Silicon Cockpit precision top bar: machined bolt brand mark,
/// real SoC/version mono readout, engine chip and hardware icon buttons.
class AppTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, required this.tab});

  final NavTab tab;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final fgEngine = ref.watch(
      systemStateProvider.select((s) => s.value?.fgEngine ?? ''),
    );
    final socName = ref.watch(
      systemStateProvider.select((s) => s.value?.socName ?? ''),
    );
    final version = ref.watch(
      systemStateProvider.select((s) => s.value?.version ?? ''),
    );

    final subtitleParts = <String>[
      if (socName.isNotEmpty) socName.toUpperCase(),
      if (version.isNotEmpty) version.toUpperCase(),
    ];
    final subtitle = subtitleParts.join(' · ');

    return AppBar(
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: pc.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: pc.accent.withValues(alpha: 0.35),
                width: 1.0,
              ),
            ),
            child: Icon(
              Icons.bolt_rounded,
              size: 16,
              color: pc.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              ),
              child: Column(
                key: ValueKey(tab),
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    switch (tab) {
                      NavTab.profiles => AppInfo.name,
                      NavTab.battery => l.titleBattery,
                      NavTab.appProfiles => l.appProfiles,
                      NavTab.perfConfig => l.perfConfig,
                    },
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          height: 1.05,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: CockpitMono.style(
                        context,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (fgEngine.isNotEmpty) ...[
          _EngineBadge(fgEngine: fgEngine),
          const SizedBox(width: AppConstants.spacing6),
        ],
        if (tab == NavTab.perfConfig) ...[
          _HeaderIconButton(
            icon: Icons.backup_rounded,
            tooltip: l.backupManager,
            onPressed: () {
              HapticFeedback.lightImpact();
              context.push(AppRoutes.backup);
            },
          ),
          const SizedBox(width: AppConstants.spacing6),
        ],
        _HeaderIconButton(
          icon: Icons.settings_rounded,
          tooltip: l.settings,
          onPressed: () {
            HapticFeedback.lightImpact();
            context.push(AppRoutes.settings);
          },
        ),
        const SizedBox(width: AppConstants.spacing12),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: pc.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
          side: BorderSide(color: pc.border, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 17, color: cs.onSurface),
          ),
        ),
      ),
    );
  }
}

class _EngineBadge extends StatelessWidget {
  const _EngineBadge({required this.fgEngine});

  final String fgEngine;

  static String _label(String engine) {
    final e = engine.toLowerCase();
    if (e.contains('lsposed')) return 'LSPosed';
    if (e.contains('cgroup')) return 'cgroup';
    return 'Poller';
  }

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return CockpitChip(
      label: _label(fgEngine),
      dotColor: pc.live,
      backgroundColor: pc.panel,
      borderColor: pc.border,
      foregroundColor: cs.onSurface,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      radius: 8,
      fontSize: 10.5,
    );
  }
}
