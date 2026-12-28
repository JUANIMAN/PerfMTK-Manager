import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/backup/data/backup_entry.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 machined confirmation dialogs for the backup manager. Each returns `true`
/// when the user confirms, `false`/`null` otherwise.

Future<bool?> showRestoreBackupDialog(BuildContext context, BackupEntry entry) {
  final pc = context.perfColors;
  return _buildBackupDialog(
    context: context,
    icon: Icons.restore_rounded,
    accent: pc.accent,
    title: context.l10n.confirmRestoreTitle,
    message: context.l10n.confirmRestoreMessage,
    entry: entry,
    confirmLabel: context.l10n.restoreBackup,
    confirmIcon: Icons.restore_rounded,
    confirmBg: pc.accent,
    confirmFg: Colors.white,
  );
}

Future<bool?> showDeleteBackupDialog(BuildContext context, BackupEntry entry) {
  final pc = context.perfColors;
  return _buildBackupDialog(
    context: context,
    icon: Icons.delete_outline_rounded,
    accent: pc.hot,
    title: context.l10n.deleteBackupTitle,
    message: context.l10n.deleteBackupConfirm,
    entry: entry,
    confirmLabel: context.l10n.delete,
    confirmIcon: Icons.delete_forever_rounded,
    confirmBg: pc.hot,
    confirmFg: Colors.white,
  );
}

Future<bool?> showDeleteAllBackupsDialog(BuildContext context) {
  final pc = context.perfColors;
  return _buildBackupDialog(
    context: context,
    icon: Icons.delete_sweep_rounded,
    accent: pc.hot,
    title: context.l10n.deleteAllBackupsTitle,
    message: context.l10n.deleteAllBackupsConfirm,
    confirmLabel: context.l10n.delete,
    confirmIcon: Icons.delete_forever_rounded,
    confirmBg: pc.hot,
    confirmFg: Colors.white,
  );
}

Future<bool?> showResetStockDialog(BuildContext context) {
  final pc = context.perfColors;
  return _buildBackupDialog(
    context: context,
    icon: Icons.warning_amber_rounded,
    accent: pc.warm,
    title: context.l10n.resetStockTitle,
    message: context.l10n.resetStockConfirm,
    confirmLabel: context.l10n.resetStockTitle,
    confirmIcon: Icons.restore_page_rounded,
    confirmBg: pc.warm,
    confirmFg: const Color(0xFF121215),
  );
}

Future<bool?> _buildBackupDialog({
  required BuildContext context,
  required IconData icon,
  required Color accent,
  required String title,
  required String message,
  BackupEntry? entry,
  required String confirmLabel,
  required IconData confirmIcon,
  required Color confirmBg,
  required Color confirmFg,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) {
      final pc = ctx.perfColors;
      final cs = Theme.of(ctx).colorScheme;
      final theme = Theme.of(ctx);

      return AlertDialog(
        backgroundColor: pc.panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: pc.border, width: 1.0),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: pc.border, width: 1.0),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: AppConstants.spacing12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            if (entry != null) ...[
              const SizedBox(height: AppConstants.spacing14),
              RecessedInset(
                radius: 12,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      Icons.archive_outlined,
                      size: 18,
                      color: accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.date,
                            style: CockpitMono.style(
                              ctx,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${entry.filename} (${entry.formattedSize})',
                            style: CockpitMono.style(
                              ctx,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.l10n.updateCancel),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: confirmBg,
              foregroundColor: confirmFg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(confirmIcon, size: 17),
            label: Text(
              confirmLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      );
    },
  );
}
