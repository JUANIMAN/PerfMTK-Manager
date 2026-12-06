import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:manager/app/routes.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/core/design/theme_provider.dart';
import 'package:manager/features/settings/presentation/widgets/about_dialog.dart';
import 'package:manager/features/settings/presentation/widgets/language_selection_sheet.dart';
import 'package:manager/features/settings/presentation/widgets/theme_selection_sheet.dart';
import 'package:manager/l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _getThemeModeText(BuildContext context, ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => context.l10n.themeSystem,
      ThemeMode.light => context.l10n.themeLight,
      ThemeMode.dark => context.l10n.themeDark,
    };
  }

  String _getLanguageText(Locale locale) {
    return switch (locale.languageCode) {
      'es' => 'Español',
      'en' => 'English',
      _ => 'English',
    };
  }

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentMode,
  ) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ThemeSelectionSheet(
        currentMode: currentMode,
        onThemeSelected: (mode) {
          ref.read(themeModeProvider.notifier).setThemeMode(mode);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => LanguageSelectionSheet(
        currentLanguage: currentLocale.languageCode,
        onLanguageSelected: (languageCode) {
          ref.read(localeProvider.notifier).setLanguage(languageCode);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final currentThemeMode = ref.watch(themeModeProvider);
    final currentLocale = ref.watch(localeProvider);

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
          CockpitSectionHeader(title: context.l10n.appearance.toUpperCase()),
          const SizedBox(height: AppConstants.spacing8),
          MachinedPanel(
            radius: 20,
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.palette_outlined,
                  iconColor: pc.accent,
                  title: context.l10n.themeMode,
                  subtitle: _getThemeModeText(context, currentThemeMode),
                  onTap: () => _showThemeDialog(context, ref, currentThemeMode),
                ),
                Divider(height: 1, color: pc.border),
                _SettingsRow(
                  icon: Icons.translate_rounded,
                  iconColor: pc.balanced,
                  title: context.l10n.language,
                  subtitle: _getLanguageText(currentLocale),
                  onTap: () => _showLanguageDialog(context, ref, currentLocale),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacing20),
          CockpitSectionHeader(
            title: context.l10n.backupManager.toUpperCase(),
          ),
          const SizedBox(height: AppConstants.spacing8),
          MachinedPanel(
            radius: 20,
            child: Column(
              children: [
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
                  subtitle: 'PerfMTK Manager',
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
    final pc = context.perfColors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing16,
          vertical: AppConstants.spacing14,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pc.border, width: 1.0),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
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
