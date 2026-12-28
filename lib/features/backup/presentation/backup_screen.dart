import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/backup/data/backup_entry.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/backup/presentation/backup_dialogs.dart';
import 'package:manager/features/backup/presentation/backup_provider.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _handleCreateBackup() async {
    unawaited(HapticFeedback.mediumImpact());
    final notifier = ref.read(backupListProvider.notifier);
    final success = await notifier.createBackup();
    if (!mounted) return;
    if (success) {
      unawaited(HapticFeedback.lightImpact());
      _showSnackBar(context.l10n.backupCreatedSuccess);
    } else {
      unawaited(HapticFeedback.heavyImpact());
      _showSnackBar(context.l10n.backupCreateError, isError: true);
    }
  }

  Future<void> _confirmRestore(BackupEntry entry) async {
    unawaited(HapticFeedback.mediumImpact());
    final confirmed = await showRestoreBackupDialog(context, entry);

    if (confirmed == true && mounted) {
      final notifier = ref.read(backupListProvider.notifier);
      final success = await notifier.restoreBackup(entry.filename);
      if (!mounted) return;
      if (success) {
        unawaited(HapticFeedback.lightImpact());
        _showSnackBar(context.l10n.restoreSuccess);
      } else {
        unawaited(HapticFeedback.heavyImpact());
        _showSnackBar(context.l10n.restoreError, isError: true);
      }
    }
  }

  Future<void> _confirmDelete(BackupEntry entry) async {
    unawaited(HapticFeedback.mediumImpact());
    final confirmed = await showDeleteBackupDialog(context, entry);

    if (confirmed == true && mounted) {
      final notifier = ref.read(backupListProvider.notifier);
      final success = await notifier.deleteBackup(entry.filename);
      if (!mounted) return;
      if (success) {
        unawaited(HapticFeedback.lightImpact());
        _showSnackBar(context.l10n.backupDeletedSuccess);
      } else {
        unawaited(HapticFeedback.heavyImpact());
        _showSnackBar(context.l10n.backupDeleteError, isError: true);
      }
    }
  }

  Future<void> _confirmDeleteAll() async {
    unawaited(HapticFeedback.heavyImpact());
    final confirmed = await showDeleteAllBackupsDialog(context);

    if (confirmed == true && mounted) {
      final notifier = ref.read(backupListProvider.notifier);
      final success = await notifier.deleteAllBackups();
      if (!mounted) return;
      if (success) {
        unawaited(HapticFeedback.lightImpact());
        _showSnackBar(context.l10n.allBackupsDeletedSuccess);
      } else {
        unawaited(HapticFeedback.heavyImpact());
        _showSnackBar(context.l10n.backupDeleteError, isError: true);
      }
    }
  }

  Future<void> _confirmResetStock() async {
    unawaited(HapticFeedback.heavyImpact());
    final confirmed = await showResetStockDialog(context);

    if (confirmed == true && mounted) {
      final notifier = ref.read(backupListProvider.notifier);
      final success = await notifier.resetStockProfiles();
      if (!mounted) return;
      if (success) {
        unawaited(HapticFeedback.lightImpact());
        _showSnackBar(context.l10n.resetStockSuccess);
      } else {
        unawaited(HapticFeedback.heavyImpact());
        _showSnackBar(context.l10n.restoreError, isError: true);
      }
    }
  }

  String _formatTotalStorage(List<BackupEntry> list) {
    int totalBytes = 0;
    for (final e in list) {
      totalBytes += e.sizeBytes;
    }
    if (totalBytes <= 0) return '0 KB';
    return '${(totalBytes / 1024).toStringAsFixed(1)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final backupsAsync = ref.watch(backupListProvider);
    final isPerformingAction = ref.watch(isPerformingBackupActionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.backupManager),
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
        actions: [
          Center(
            child: CockpitIconButton(
              icon: Icons.refresh_rounded,
              tooltip: context.l10n.refresh,
              onPressed: isPerformingAction
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      ref.read(backupListProvider.notifier).refresh();
                    },
            ),
          ),
          backupsAsync.maybeWhen(
            data: (list) => list.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(left: AppConstants.spacing6),
                    child: Center(
                      child: CockpitIconButton(
                        icon: Icons.delete_sweep_rounded,
                        iconColor: pc.hot.withValues(alpha: 0.9),
                        tooltip: context.l10n.deleteAllBackupsTitle,
                        onPressed:
                            isPerformingAction ? null : _confirmDeleteAll,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: AppConstants.spacing12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(backupListProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spacing16,
                AppConstants.spacing12,
                AppConstants.spacing16,
                AppConstants.spacing40,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // 1. Snapshot Action & Stats Machined Panel
                  MachinedPanel(
                    radius: 20,
                    padding: const EdgeInsets.all(AppConstants.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: pc.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: pc.border, width: 1.0),
                              ),
                              child: Icon(
                                Icons.add_moderator_rounded,
                                color: pc.accent,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacing12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.createBackup,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.l10n.createBackupDesc,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        backupsAsync.maybeWhen(
                          data: (list) => Padding(
                            padding: const EdgeInsets.only(top: AppConstants.spacing14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildStatCell(
                                    context: context,
                                    icon: Icons.folder_zip_rounded,
                                    color: pc.accent,
                                    title: '${list.length} / 16',
                                    subtitle: context.l10n.backupsCountLabel,
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spacing8),
                                Expanded(
                                  child: _buildStatCell(
                                    context: context,
                                    icon: Icons.data_usage_rounded,
                                    color: pc.live,
                                    title: _formatTotalStorage(list),
                                    subtitle: context.l10n.storageUsed,
                                  ),
                                ),
                                const SizedBox(width: AppConstants.spacing8),
                                Expanded(
                                  child: _buildStatCell(
                                    context: context,
                                    icon: Icons.tune_rounded,
                                    color: pc.balanced,
                                    title: '${ProfileType.values.length} .conf',
                                    subtitle: context.l10n.profiles,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          orElse: () => const SizedBox.shrink(),
                        ),
                        const SizedBox(height: AppConstants.spacing14),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: FilledButton.icon(
                            onPressed: isPerformingAction ? null : _handleCreateBackup,
                            icon: isPerformingAction
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: Text(
                              isPerformingAction
                                  ? context.l10n.creatingBackup
                                  : context.l10n.createBackup,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacing20),

                  // 2. Section Header: Available Snapshots
                  CockpitSectionHeader(
                    title: context.l10n.backupTitle.toUpperCase(),
                    trailing: backupsAsync.whenOrNull(
                      data: (list) => CockpitChip(label: '${list.length} snapshots'),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacing10),

                  // 3. List of Backups / Empty State
                  backupsAsync.when(
                    data: (list) {
                      if (list.isEmpty) {
                        return MachinedPanel(
                          radius: 20,
                          padding: const EdgeInsets.all(AppConstants.spacing28),
                          child: Column(
                            children: [
                              Icon(
                                Icons.folder_off_outlined,
                                size: 42,
                                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: AppConstants.spacing12),
                              Text(
                                context.l10n.noBackupsFound,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppConstants.spacing6),
                              Text(
                                context.l10n.noBackupsDesc,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppConstants.spacing16),
                              OutlinedButton.icon(
                                onPressed: isPerformingAction ? null : _handleCreateBackup,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(context.l10n.createBackup),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: list.map((entry) {
                          final isLatest = entry.index == 1;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppConstants.spacing10),
                            child: MachinedPanel(
                              radius: 18,
                              borderWidth: isLatest ? 1.4 : 1.0,
                              borderColor: isLatest ? pc.accent : null,
                              padding: const EdgeInsets.all(AppConstants.spacing14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      RecessedInset(
                                        radius: 9,
                                        borderColor: isLatest ? pc.accent : null,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          '#${entry.index}',
                                          style: CockpitMono.style(
                                            context,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: isLatest ? pc.accent : cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppConstants.spacing10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    entry.date,
                                                    style: theme.textTheme.titleSmall?.copyWith(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 13,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (isLatest) ...[
                                                  const SizedBox(width: 6),
                                                  CockpitChip(
                                                    label: context.l10n.backupLatestBadge,
                                                    backgroundColor:
                                                        pc.accent.withValues(alpha: 0.14),
                                                    borderColor:
                                                        pc.accent.withValues(alpha: 0.4),
                                                    foregroundColor: pc.accent,
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              entry.filename,
                                              style: CockpitMono.style(
                                                context,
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
                                  const SizedBox(height: AppConstants.spacing12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            CockpitChip(
                                              icon: Icons.inventory_2_outlined,
                                              label: entry.formattedSize,
                                              foregroundColor:
                                                  cs.onSurfaceVariant,
                                            ),
                                            CockpitChip(
                                              icon: Icons.tune_rounded,
                                              label: '4 .conf',
                                              foregroundColor:
                                                  cs.onSurfaceVariant,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppConstants.spacing8),
                                      CockpitIconButton(
                                        icon: Icons.delete_outline_rounded,
                                        iconColor:
                                            pc.hot.withValues(alpha: 0.9),
                                        tooltip: context.l10n.delete,
                                        onPressed: isPerformingAction
                                            ? null
                                            : () => _confirmDelete(entry),
                                      ),
                                      const SizedBox(width: 6),
                                      Opacity(
                                        opacity: isPerformingAction ? 0.4 : 1.0,
                                        child: Material(
                                          color: pc.live.withValues(alpha: 0.14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(9),
                                            side: BorderSide(
                                              color: pc.live
                                                  .withValues(alpha: 0.45),
                                              width: 1.0,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: InkWell(
                                            onTap: isPerformingAction
                                                ? null
                                                : () => _confirmRestore(entry),
                                            child: Container(
                                              height: 34,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .settings_backup_restore_rounded,
                                                    size: 15,
                                                    color: pc.live,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    context.l10n.restoreBackup,
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 11.5,
                                                      color: pc.live,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppConstants.spacing24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (err, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstants.spacing16),
                        child: Text(
                          err.toString(),
                          style: TextStyle(color: pc.hot),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppConstants.spacing16),

                  // 4. Factory Reset Panel
                  MachinedPanel(
                    radius: 20,
                    borderColor: pc.warm.withValues(alpha: 0.45),
                    padding: const EdgeInsets.all(AppConstants.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: pc.warm.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: pc.warm.withValues(alpha: 0.35),
                                  width: 1.0,
                                ),
                              ),
                              child: Icon(
                                Icons.settings_backup_restore_rounded,
                                color: pc.warm,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacing10),
                            Expanded(
                              child: Text(
                                context.l10n.resetStockTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: pc.warm,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacing10),
                        Text(
                          context.l10n.resetStockDesc,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing14),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: pc.warm,
                            side: BorderSide(
                              color: pc.warm.withValues(alpha: 0.55),
                            ),
                          ),
                          icon: const Icon(Icons.restart_alt_rounded, size: 18),
                          label: Text(context.l10n.resetStockTitle),
                          onPressed: isPerformingAction ? null : _confirmResetStock,
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCell({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    final cs = Theme.of(context).colorScheme;

    return RecessedInset(
      radius: 12,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing8,
        vertical: AppConstants.spacing10,
      ),
      child: Column(
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 4),
          Text(
            title,
            style: CockpitMono.style(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: CockpitMono.style(
              context,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
