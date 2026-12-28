import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/settings/presentation/widgets/custom_selection_tile.dart';
import 'package:manager/l10n/l10n.dart';

class LanguageSelectionSheet extends StatelessWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageSelected;

  const LanguageSelectionSheet({
    super.key,
    required this.currentLanguage,
    required this.onLanguageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    final languages = [
      (
        code: 'en',
        iconText: 'EN',
        color: pc.live,
        title: 'English',
        subtitle: 'English',
      ),
      (
        code: 'es',
        iconText: 'ES',
        color: pc.warm,
        title: 'Español',
        subtitle: 'Spanish',
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing20,
          0,
          AppConstants.spacing20,
          AppConstants.spacing20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: pc.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: pc.border, width: 1.0),
                  ),
                  child: Icon(
                    Icons.translate_rounded,
                    size: 18,
                    color: pc.accent,
                  ),
                ),
                const SizedBox(width: AppConstants.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.selectLanguage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        context.l10n.language,
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing16),
            ...languages.map(
              (lang) => SelectionTile(
                iconText: lang.iconText,
                iconColor: lang.color,
                title: lang.title,
                subtitle: lang.subtitle,
                isSelected: currentLanguage == lang.code,
                onTap: () => onLanguageSelected(lang.code),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
