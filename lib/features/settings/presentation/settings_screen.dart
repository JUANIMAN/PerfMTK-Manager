import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/routes.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/core/design/theme_provider.dart';
import 'package:manager/features/settings/presentation/widgets/about_dialog.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/system_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Silicon Cockpit Settings screen with live System Diagnostics hero,
/// 1-tap inline Theme/Language controls, and System utilities.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _getThemeModeText(BuildContext context, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => context.l10n.themeSystem,
      ThemeMode.light => context.l10n.themeLight,
      ThemeMode.dark => context.l10n.themeDark,
    };
  }

  static String _engineShortLabel(String engine) {
    final e = engine.toLowerCase();
    if (e.contains('lsposed')) return 'LSPosed';
    if (e.contains('cgroup')) return 'cgroup';
    if (engine.isEmpty) return '—';
    return 'Poller';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final currentThemeMode = ref.watch(themeModeProvider);
    final currentLocale = ref.watch(localeProvider);
    final sysState = ref.watch(systemStateProvider).value;

    final aboutParts = <String>[
      if (sysState != null && sysState.version.isNotEmpty)
        'PerfMTK v${sysState.version}',
      if (sysState != null && sysState.socName.isNotEmpty)
        sysState.socName.toUpperCase(),
    ];
    final aboutSubtitle =
        aboutParts.isNotEmpty ? aboutParts.join(' · ') : 'PerfMTK Manager';

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
        leading: Center(
          child: CockpitIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: context.l10n.back,
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing16,
          AppConstants.spacing12,
          AppConstants.spacing16,
          AppConstants.spacing32,
        ),
        children: [
          if (sysState != null) ...[
            _SystemDiagnosticsPanel(
              sysState: sysState,
              engineLabel: _engineShortLabel(sysState.fgEngine),
            ),
            const SizedBox(height: AppConstants.spacing20),
          ],
          CockpitSectionHeader(title: context.l10n.appearance.toUpperCase()),
          const SizedBox(height: AppConstants.spacing8),
          MachinedPanel(
            radius: 20,
            child: Column(
              children: [
                _buildThemeSection(context, ref, currentThemeMode),
                Divider(height: 1, color: pc.border),
                _buildLanguageSection(context, ref, currentLocale),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing20),
          CockpitSectionHeader(
            title: context.l10n.themeSystem.toUpperCase(),
          ),
          const SizedBox(height: AppConstants.spacing8),
          MachinedPanel(
            radius: 20,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.monitor_heart_outlined,
                  iconColor: pc.accent,
                  title: context.l10n.engineDiagnostics,
                  subtitle: context.l10n.engineDiagnosticsSubtitle,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push(AppRoutes.diagnostics);
                  },
                ),
                Divider(height: 1, color: pc.border),
                _SettingsRow(
                  icon: Icons.backup_outlined,
                  iconColor: pc.live,
                  title: context.l10n.backupManager,
                  subtitle: context.l10n.backupTitle,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.push(AppRoutes.backup);
                  },
                ),
                Divider(height: 1, color: pc.border),
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: cs.onSurfaceVariant,
                  title: context.l10n.about,
                  subtitle: aboutSubtitle,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    showDialog(
                      context: context,
                      builder: (_) => const CustomAboutDialog(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSection(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentThemeMode,
  ) {
    final theme = Theme.of(context);
    final pc = context.perfColors;

    final themeOptions = <({ThemeMode mode, IconData icon, String label})>[
      (
        mode: ThemeMode.system,
        icon: Icons.brightness_auto_rounded,
        label: context.l10n.themeSystem,
      ),
      (
        mode: ThemeMode.light,
        icon: Icons.light_mode_rounded,
        label: context.l10n.themeLight,
      ),
      (
        mode: ThemeMode.dark,
        icon: Icons.dark_mode_rounded,
        label: context.l10n.themeDark,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _HeaderIconBox(
                icon: Icons.palette_outlined,
                color: pc.accent,
              ),
              const SizedBox(width: AppConstants.spacing12),
              Expanded(
                child: Text(
                  context.l10n.themeMode,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CockpitChip(
                label: _getThemeModeText(context, currentThemeMode),
                backgroundColor: pc.accent.withValues(alpha: 0.12),
                borderColor: pc.accent.withValues(alpha: 0.38),
                foregroundColor: pc.accent,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing10),
          Row(
            children: [
              for (var i = 0; i < themeOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _InlineSelectorChip(
                    icon: themeOptions[i].icon,
                    label: themeOptions[i].label,
                    selected: currentThemeMode == themeOptions[i].mode,
                    accent: pc.accent,
                    onTap: () {
                      if (currentThemeMode != themeOptions[i].mode) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(themeOptions[i].mode);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSection(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    final theme = Theme.of(context);
    final pc = context.perfColors;

    final langOptions = <({String code, String badge, String label})>[
      (code: 'en', badge: 'EN', label: 'English'),
      (code: 'es', badge: 'ES', label: 'Español'),
    ];

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _HeaderIconBox(
                icon: Icons.translate_rounded,
                color: pc.balanced,
              ),
              const SizedBox(width: AppConstants.spacing12),
              Expanded(
                child: Text(
                  context.l10n.language,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CockpitChip(
                label: currentLocale.languageCode.toUpperCase(),
                backgroundColor: pc.balanced.withValues(alpha: 0.12),
                borderColor: pc.balanced.withValues(alpha: 0.38),
                foregroundColor: pc.balanced,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing10),
          Row(
            children: [
              for (var i = 0; i < langOptions.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _InlineSelectorChip(
                    monoBadge: langOptions[i].badge,
                    label: langOptions[i].label,
                    selected:
                        currentLocale.languageCode == langOptions[i].code,
                    accent: pc.balanced,
                    onTap: () {
                      if (currentLocale.languageCode != langOptions[i].code) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(localeProvider.notifier)
                            .setLanguage(langOptions[i].code);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SystemDiagnosticsPanel extends StatelessWidget {
  const _SystemDiagnosticsPanel({
    required this.sysState,
    required this.engineLabel,
  });

  final SystemState sysState;
  final String engineLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    final title = sysState.version.isNotEmpty
        ? 'PerfMTK v${sysState.version}'
        : 'PerfMTK Manager';
    final subParts = <String>[
      if (sysState.socName.isNotEmpty) sysState.socName.toUpperCase(),
      if (sysState.socArch.isNotEmpty) sysState.socArch,
    ];
    final subtitle = subParts.join(' · ');

    return MachinedPanel(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DotMatrixLayer(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing14),
              child: Row(
                children: [
                  _HeaderIconBox(
                    icon: Icons.memory_rounded,
                    color: pc.accent,
                    size: 38,
                  ),
                  const SizedBox(width: AppConstants.spacing12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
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
                              fontSize: 10.5,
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
                  if (sysState.fgEngine.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CockpitChip(
                      dotColor: pc.live,
                      label: engineLabel,
                      backgroundColor: pc.panel,
                      borderColor: pc.border,
                      foregroundColor: cs.onSurface,
                    ),
                  ],
                ],
              ),
            ),
          ),
          Divider(height: 1, color: pc.border),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _DiagCell(
                        label: 'SOC',
                        value: sysState.socName.isNotEmpty
                            ? sysState.socName.toUpperCase()
                            : 'MediaTek',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DiagCell(
                        label: 'GPU DRIVER',
                        value: sysState.gpuType.isNotEmpty
                            ? sysState.gpuType
                            : '—',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _DiagCell(
                        label: 'ENGINE',
                        value: engineLabel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DiagCell(
                        label: 'DRIVERS',
                        value: sysState.driversActive > 0
                            ? '${sysState.driversActive} active'
                            : '—',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagCell extends StatelessWidget {
  const _DiagCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return RecessedInset(
      radius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: CockpitMono.style(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconBox extends StatelessWidget {
  const _HeaderIconBox({
    required this.icon,
    required this.color,
    this.size = 36,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pc.border, width: 1.0),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

class _InlineSelectorChip extends StatelessWidget {
  const _InlineSelectorChip({
    this.icon,
    this.monoBadge,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData? icon;
  final String? monoBadge;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: accent.withValues(alpha: 0.12),
          highlightColor: accent.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? accent.withValues(alpha: 0.14) : pc.inset,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? accent : pc.border,
                width: selected ? 1.35 : 1.0,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 15,
                      color: selected ? accent : cs.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                  ] else if (monoBadge != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? accent.withValues(alpha: 0.2)
                            : pc.panel,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: selected
                              ? accent.withValues(alpha: 0.4)
                              : pc.border,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        monoBadge!,
                        style: CockpitMono.style(
                          context,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: selected ? accent : cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 12,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected ? accent : cs.onSurfaceVariant,
                        ),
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

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing14,
          vertical: AppConstants.spacing14,
        ),
        child: Row(
          children: [
            _HeaderIconBox(icon: icon, color: iconColor),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: CockpitMono.style(
                      context,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: cs.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
