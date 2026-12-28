import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/data/models/engine_diagnostics.dart';
import 'package:manager/features/system/presentation/session_profiler_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// Compact summary card for AdaptiveBudget, RenderBooster, Dynamic LMKD,
/// and the in-memory gaming Session Profiler.
class AdaptiveSessionCard extends ConsumerWidget {
  const AdaptiveSessionCard({
    super.key,
    required this.diag,
  });

  final EngineDiagnostics diag;

  String _formatDuration(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
    return '${d.inSeconds}s';
  }

  String _tipText(BuildContext context, SessionTipKind tip) {
    final l10n = context.l10n;
    return switch (tip) {
      SessionTipKind.mcupmThrottle => l10n.diagTipMcupmThrottle,
      SessionTipKind.highPsiFull => l10n.diagTipHighPsiFull,
      SessionTipKind.fpsgoClampsRescued => l10n.diagTipFpsgoClamps,
      SessionTipKind.healthy => l10n.diagTipBalancedHealthy,
    };
  }

  Color _tipColor(PerfColors pc, SessionTipKind tip) {
    return switch (tip) {
      SessionTipKind.mcupmThrottle => pc.hot,
      SessionTipKind.highPsiFull => pc.warm,
      SessionTipKind.fpsgoClampsRescued => pc.accent,
      SessionTipKind.healthy => pc.live,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final profilerState = ref.watch(sessionProfilerProvider);
    final session = profilerState.displaySession;

    final ab = diag.adaptiveBudget;
    final rb = diag.renderBooster;
    final lmkd = diag.lmkd;

    final abColor = !ab.enabled
        ? cs.outline
        : (ab.active ? pc.accent : pc.live);
    final lmkdColor = !lmkd.supported
        ? cs.outline
        : (lmkd.rolledBack ? pc.warm : (lmkd.active ? pc.live : cs.outline));
    final instantCpuTj = diag.cpuTempC ?? ab.cpuTempC;

    return MachinedPanel(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                CockpitChip(
                  dotColor: abColor,
                  label: '${l10n.diagAdaptiveBudget}: ${ab.mode}',
                  backgroundColor: abColor.withValues(alpha: 0.12),
                  borderColor: abColor.withValues(alpha: 0.35),
                  foregroundColor: abColor,
                ),
                if (instantCpuTj != null)
                  CockpitChip(
                    label:
                        '${l10n.diagCpuTempInstant}: ${instantCpuTj.toStringAsFixed(1)}°C',
                    backgroundColor: pc.panel,
                    borderColor: pc.border,
                    foregroundColor: cs.onSurface,
                  ),
                CockpitChip(
                  dotColor: rb.fpsgoClampDetected > 0 ? pc.accent : pc.live,
                  label:
                      '${l10n.diagRenderBooster}: ${rb.policyMode.isNotEmpty ? rb.policyMode : "auto"}',
                  backgroundColor: pc.panel,
                  borderColor: pc.border,
                  foregroundColor: cs.onSurface,
                ),
                CockpitChip(
                  dotColor: lmkdColor,
                  label:
                      '${l10n.diagLmkdDynamic}: ${lmkd.active ? "ON" : (lmkd.rolledBack ? "ROLLBACK" : "OFF")}',
                  backgroundColor: lmkdColor.withValues(alpha: 0.12),
                  borderColor: lmkdColor.withValues(alpha: 0.35),
                  foregroundColor: lmkdColor,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: pc.border),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _CompactMetric(
                        label: l10n.diagSessionClampsRescued.toUpperCase(),
                        value: '${rb.fpsgoClampDetected}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CompactMetric(
                        label: l10n.diagSessionPeakPsiFull.toUpperCase(),
                        value: '${lmkd.psiFull.toStringAsFixed(1)}%',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing12),
                Text(
                  session == null
                      ? l10n.diagSessionProfiler.toUpperCase()
                      : '${l10n.diagSessionProfiler.toUpperCase()} · '
                          '${session.isActive ? l10n.diagSessionActive : l10n.diagSessionLast} '
                          '(${_formatDuration(session.duration)})',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 8),
                if (session == null)
                  Text(
                    l10n.diagSessionNone,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionAvgFps.toUpperCase(),
                          value: session.avgFps != null
                              ? session.avgFps!.toStringAsFixed(1)
                              : '—',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionAvgPower.toUpperCase(),
                          value: session.avgPowerW != null
                              ? '${session.avgPowerW!.toStringAsFixed(2)} W'
                              : '—',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionSamples.toUpperCase(),
                          value: '${session.sampleCount}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionPeakTemp.toUpperCase(),
                          value: _formatPeakTemp(session),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionMcupmPct.toUpperCase(),
                          value: '${session.mcupmThrottledPct.toStringAsFixed(0)}%',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CompactMetric(
                          label: l10n.diagSessionAdaptiveEngaged.toUpperCase(),
                          value: session.adaptiveModes.isEmpty
                              ? '—'
                              : session.adaptiveModes.join(', '),
                        ),
                      ),
                    ],
                  ),
                  if (session.tips.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final tip in session.tips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              tip == SessionTipKind.healthy
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.info_outline_rounded,
                              size: 14,
                              color: _tipColor(pc, tip),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _tipText(context, tip),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPeakTemp(SessionSummary session) {
    final core = session.peakCpuTempC ?? session.peakSocTempC;
    final batt = session.peakBatteryTempC;
    if (core != null && batt != null) {
      return '${core.toStringAsFixed(1)} / $batt°C';
    }
    if (core != null) return '${core.toStringAsFixed(1)}°C';
    if (batt != null) return '$batt°C';
    return '—';
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({
    required this.label,
    required this.value,
  });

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
                  fontSize: 9.5,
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
              fontSize: 11.5,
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
