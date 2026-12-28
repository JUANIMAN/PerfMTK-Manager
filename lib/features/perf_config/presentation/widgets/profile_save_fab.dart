import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/profile_config.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 machined Floating Action Button bar with Undo and Save actions for profile edits.
class ProfileSaveFab extends ConsumerWidget {
  final ProfileType profile;
  final ProfileEditorState editorState;
  final ProfileConfig savedConfig;
  final Color color;

  const ProfileSaveFab({
    super.key,
    required this.profile,
    required this.editorState,
    required this.savedConfig,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pc = context.perfColors;
    final cs = theme.colorScheme;
    final isSaving = editorState.isSaving;
    final isDark = context.isDarkMode;
    final fgOnSave =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : const Color(0xFF121215);
    final dockShadow = isDark
        ? const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ]
        : const [
            BoxShadow(
              color: Color(0x140F0F14),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Undo machined square button (44x44, radius 12)
        Tooltip(
          message: context.l10n.revertChanges,
          child: Opacity(
            opacity: isSaving ? 0.45 : 1.0,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: pc.panel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: pc.border, width: 1.0),
                boxShadow: dockShadow,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: isSaving
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          ref
                              .read(profileEditorProvider(profile).notifier)
                              .revert(savedConfig);
                        },
                  child: Center(
                    child: Icon(
                      Icons.undo_rounded,
                      size: 18,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.spacing8),

        // Save machined rectangular button (height 44, radius 12)
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: isSaving ? color.withValues(alpha: 0.65) : color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 1.0),
            boxShadow: isSaving ? null : dockShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isSaving
                  ? null
                  : () async {
                      unawaited(HapticFeedback.mediumImpact());
                      final ok = await ref
                          .read(profileEditorProvider(profile).notifier)
                          .save();
                      if (context.mounted) {
                        final saveError = ref
                            .read(profileEditorProvider(profile))
                            .errorMessage;
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? context.l10n.configSaved
                                  : (saveError ??
                                        context.l10n.configSaveError),
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor:
                                ok ? null : theme.colorScheme.error,
                          ),
                        );
                      }
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSaving)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: fgOnSave.withValues(alpha: 0.85),
                        ),
                      )
                    else
                      Icon(Icons.save_rounded, size: 18, color: fgOnSave),
                    const SizedBox(width: 8),
                    Text(
                      isSaving
                          ? context.l10n.savingConfig
                          : context.l10n.saveChanges,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: fgOnSave,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
