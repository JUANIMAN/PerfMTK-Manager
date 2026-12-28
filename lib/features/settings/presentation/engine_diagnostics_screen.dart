import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/data/models/engine_diagnostics.dart';
import 'package:manager/features/system/presentation/adaptive_session_card.dart';
import 'package:manager/features/system/presentation/system_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// Live daemon diagnostics screen backed by `DIAG_JSON` / `perfmtk --diag-json`.
class EngineDiagnosticsScreen extends ConsumerWidget {
  const EngineDiagnosticsScreen({super.key});

  String _formatUptime(int uptimeMs) {
    if (uptimeMs <= 0) return '0s';
    final d = Duration(milliseconds: uptimeMs);
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
    return '${d.inSeconds}s';
  }

  Future<void> _copySanitizedJson(
    BuildContext context,
    EngineDiagnostics diag,
  ) async {
    final formatted = const JsonEncoder.withIndent(
      '  ',
    ).convert(diag.toSanitizedJson());
    await Clipboard.setData(ClipboardData(text: formatted));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.diagCopied)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDiag = ref.watch(engineDiagnosticsProvider);
    final diag = asyncDiag.value;
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.engineDiagnostics),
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
          if (diag != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: CockpitIconButton(
                icon: Icons.copy_rounded,
                tooltip: context.l10n.diagCopyJson,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _copySanitizedJson(context, diag);
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CockpitIconButton(
              icon: Icons.refresh_rounded,
              tooltip: context.l10n.diagRefresh,
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.invalidate(engineDiagnosticsProvider);
              },
            ),
          ),
        ],
      ),
      body: asyncDiag.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _UnavailableView(
          onRetry: () => ref.invalidate(engineDiagnosticsProvider),
        ),
        data: (data) {
          if (data == null) {
            return _UnavailableView(
              onRetry: () => ref.invalidate(engineDiagnosticsProvider),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(engineDiagnosticsProvider.future),
            child: ListView(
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
                CockpitSectionHeader(
                  title: context.l10n.diagSectionFsm.toUpperCase(),
                ),
                const SizedBox(height: AppConstants.spacing8),
                _FsmPanel(diag: data, uptimeText: _formatUptime(data.uptimeMs)),
                const SizedBox(height: AppConstants.spacing20),
                CockpitSectionHeader(
                  title: context.l10n.diagSectionIo.toUpperCase(),
                ),
                const SizedBox(height: AppConstants.spacing8),
                _IoPanel(io: data.io),
                const SizedBox(height: AppConstants.spacing20),
                CockpitSectionHeader(
                  title: context.l10n.diagSectionReactor.toUpperCase(),
                ),
                const SizedBox(height: AppConstants.spacing8),
                _ReactorPanel(
                  queue: data.eventQueue,
                  worker: data.asyncWorker,
                  fastPath: data.fastPath,
                ),
                const SizedBox(height: AppConstants.spacing20),
                CockpitSectionHeader(
                  title: context.l10n.diagSectionHookDrivers.toUpperCase(),
                ),
                const SizedBox(height: AppConstants.spacing8),
                _HookAndDriversPanel(
                  powerhook: data.powerhook,
                  thermalhook: data.thermalhook,
                  drivers: data.drivers,
                ),
                const SizedBox(height: AppConstants.spacing20),
                CockpitSectionHeader(
                  title: context.l10n.diagSectionAdaptiveSession.toUpperCase(),
                ),
                const SizedBox(height: AppConstants.spacing8),
                AdaptiveSessionCard(diag: data),
                const SizedBox(height: AppConstants.spacing16),
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () => _copySanitizedJson(context, data),
                    icon: Icon(Icons.copy_rounded, size: 18, color: pc.accent),
                    label: Text(
                      context.l10n.diagCopyJson,
                      style: TextStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: pc.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing24),
        child: MachinedPanel(
          radius: 20,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.monitor_heart_outlined, size: 40, color: pc.accent),
                const SizedBox(height: AppConstants.spacing12),
                Text(
                  context.l10n.diagUnavailable,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.diagUnavailableDesc,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacing16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(context.l10n.diagRefresh),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FsmPanel extends StatelessWidget {
  const _FsmPanel({required this.diag, required this.uptimeText});

  final EngineDiagnostics diag;
  final String uptimeText;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final fsm = diag.fsm;
    final thermalColor = switch (fsm.thermal) {
      'THERMAL_EMERGENCY' => pc.hot,
      'THERMAL_SOFT_THROTTLED' => pc.warm,
      _ => pc.live,
    };

    return MachinedPanel(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DotMatrixLayer(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing14),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  CockpitChip(
                    dotColor: fsm.display == 'DISPLAY_ON' ? pc.live : cs.outline,
                    label: fsm.display,
                    backgroundColor: pc.panel,
                    borderColor: pc.border,
                    foregroundColor: cs.onSurface,
                  ),
                  CockpitChip(
                    label: fsm.policy,
                    backgroundColor: pc.accent.withValues(alpha: 0.12),
                    borderColor: pc.accent.withValues(alpha: 0.35),
                    foregroundColor: pc.accent,
                  ),
                  CockpitChip(
                    label: fsm.fgState,
                    backgroundColor: pc.panel,
                    borderColor: pc.border,
                    foregroundColor: cs.onSurface,
                  ),
                  CockpitChip(
                    dotColor: thermalColor,
                    label: fsm.thermal,
                    backgroundColor: thermalColor.withValues(alpha: 0.12),
                    borderColor: thermalColor.withValues(alpha: 0.35),
                    foregroundColor: thermalColor,
                  ),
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
                      child: _MetricTile(
                        label: 'ACTIVE PROFILE',
                        value: fsm.activeProfile,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: 'DEFAULT / OFF',
                        value: '${fsm.defaultProfile} / ${fsm.screenOffProfile}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: context.l10n.diagUptime.toUpperCase(),
                        value: uptimeText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: context.l10n.diagSeq.toUpperCase(),
                        value: '#${fsm.transitionSeq} · v${diag.version}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'SOC / BATT',
                        value:
                            '${fsm.socTempC.toStringAsFixed(1)}°C / ${fsm.battTempC.toStringAsFixed(1)}°C',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetricTile(
                        label: 'FG PID / APP',
                        value: fsm.fgPid > 0 ? '${fsm.fgPid}' : 'none',
                      ),
                    ),
                  ],
                ),
                if (diag.mcupm.cpuCeilings.isNotEmpty ||
                    diag.mcupm.cpuLimit > 0 ||
                    diag.mcupm.gpuLimit > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          label: context.l10n.diagMcupm.toUpperCase(),
                          value:
                              'cpu=${diag.mcupm.cpuLimit} · gpu=${diag.mcupm.gpuLimit}'
                              '${diag.mcupm.cpuCeilings.isNotEmpty ? ' · ${diag.mcupm.cpuCeilings}' : ''}',
                          valueColor:
                              (diag.mcupm.cpuLimit > 0 || diag.mcupm.gpuLimit > 0)
                                  ? pc.warm
                                  : pc.live,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IoPanel extends StatelessWidget {
  const _IoPanel({required this.io});

  final EngineIoDiag io;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return MachinedPanel(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: context.l10n.diagWrites.toUpperCase(),
                    value: '${io.writeOk} OK / ${io.writeErr} ERR',
                    valueColor: io.writeErr > 0 ? pc.warm : pc.live,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: context.l10n.diagReads.toUpperCase(),
                    value: '${io.readOk} OK / ${io.readErr} ERR',
                    valueColor: io.readErr > 0 ? pc.warm : pc.live,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              io.recentErrors.isEmpty
                  ? context.l10n.diagNoIoErrors
                  : context.l10n.diagRecentErrors,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            if (io.recentErrors.isNotEmpty) ...[
              const SizedBox(height: 6),
              for (final e in io.recentErrors) ...[
                RecessedInset(
                  radius: 10,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      CockpitChip(
                        label: '${e.op.toUpperCase()} · E${e.errno} ×${e.count}',
                        backgroundColor: pc.warm.withValues(alpha: 0.14),
                        borderColor: pc.warm.withValues(alpha: 0.4),
                        foregroundColor: pc.warm,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.path,
                          style: CockpitMono.style(
                            context,
                            fontSize: 10.5,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ReactorPanel extends StatelessWidget {
  const _ReactorPanel({
    required this.queue,
    required this.worker,
    required this.fastPath,
  });

  final EngineQueueDiag queue;
  final EngineAsyncWorkerDiag worker;
  final EngineFastPathDiag fastPath;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final asyncSlow = worker.slowestDriver.isNotEmpty
        ? ' · max ${worker.maxProfileMs}ms (${worker.slowestDriver} ${worker.slowestDriverMs}ms)'
        : '';
    final fastSlow = fastPath.slowestDriver.isNotEmpty
        ? ' · ${fastPath.slowestDriver} ${fastPath.slowestDriverMs}ms'
        : '';
    return MachinedPanel(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: context.l10n.diagEventQueue.toUpperCase(),
                    value:
                        '${queue.pending}/${queue.capacity} · push ${queue.pushed} · drop ${queue.dropped}',
                    valueColor: queue.dropped > 0 ? pc.warm : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: context.l10n.diagFastPath.toUpperCase(),
                    value:
                        'last ${fastPath.lastMs}ms · max ${fastPath.maxMs}ms$fastSlow',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: context.l10n.diagAsyncWorker.toUpperCase(),
                    value:
                        'prof=${worker.jobsProfile} (${worker.lastProfileMs}ms$asyncSlow) · saf=${worker.jobsSafety} · thrm=${worker.jobsThermal} · cmp=${worker.jobsCompaction}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HookAndDriversPanel extends StatelessWidget {
  const _HookAndDriversPanel({
    required this.powerhook,
    required this.thermalhook,
    required this.drivers,
  });

  final EnginePowerHookDiag powerhook;
  final EngineThermalHookDiag thermalhook;
  final List<EngineDriverDiag> drivers;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final hookLabel = powerhook.wrapped
        ? (powerhook.active
              ? context.l10n.powerhookActive
              : context.l10n.powerhookPassthrough)
        : context.l10n.powerhookInactive;
    final hookColor = powerhook.wrapped
        ? (powerhook.active ? pc.live : pc.balanced)
        : cs.onSurfaceVariant;
    final thermalLabel = thermalhook.wrapped
        ? (thermalhook.active
              ? context.l10n.thermalhookActive
              : context.l10n.thermalhookPassthrough)
        : context.l10n.thermalhookInactive;
    final thermalColor = thermalhook.wrapped
        ? (thermalhook.active ? pc.warm : pc.balanced)
        : cs.onSurfaceVariant;

    return MachinedPanel(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HookStatusRow(
              dotColor: hookColor,
              label: '$hookLabel · ABI v${powerhook.abiVersion}',
              meta: 'HAL PID ${powerhook.halPid} · flags ${powerhook.flags}',
            ),
            const SizedBox(height: 8),
            _HookStatusRow(
              dotColor: thermalColor,
              label: thermalLabel,
              meta: 'HAL PID ${thermalhook.halPid} · guard ${thermalhook.guard}',
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.diagDriversCount(drivers.length),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final d in drivers)
                  CockpitChip(
                    dotColor: d.isAsync ? pc.balanced : pc.live,
                    label: '${d.name} (${d.isAsync ? 'async' : 'fast'})',
                    backgroundColor: pc.inset,
                    borderColor: pc.border,
                    foregroundColor: cs.onSurface,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HookStatusRow extends StatelessWidget {
  const _HookStatusRow({
    required this.dotColor,
    required this.label,
    required this.meta,
  });

  final Color dotColor;
  final String label;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        CockpitChip(
          dotColor: dotColor,
          label: label,
          backgroundColor: dotColor.withValues(alpha: 0.12),
          borderColor: dotColor.withValues(alpha: 0.35),
          foregroundColor: dotColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            meta,
            style: CockpitMono.style(
              context,
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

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
              color: valueColor ?? cs.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
