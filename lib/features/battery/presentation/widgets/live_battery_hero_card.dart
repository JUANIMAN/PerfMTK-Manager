import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 EV Power Cockpit Hero: 240° sweep arc gauge, live wattage sparkline,
/// and 4-column electrical telemetry footer.
class LiveBatteryHeroCard extends StatelessWidget {
  final SystemState state;
  final bool hasHardwareBypass;
  final List<double> powerHistory;

  const LiveBatteryHeroCard({
    super.key,
    required this.state,
    this.hasHardwareBypass = false,
    this.powerHistory = const [],
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final l10n = context.l10n;

    final capacity = state.batteryCapacityPct ?? 50;
    final status = state.chargeStatus.toLowerCase();
    final isDischarging = status == 'discharging';
    final isCharging = status == 'charging';
    final isFull = status == 'full' || (capacity >= 100 && !isDischarging);
    final isConnectedToPower =
        !isDischarging && (isCharging || isFull || status == 'not charging');
    final isBypassActive = isConnectedToPower && state.chargeBypass;
    final isCareSuspended = isConnectedToPower && state.batteryCareSuspended;

    final currentMa = state.chargeCurrentNowMa ?? 0;
    final voltageMv = state.chargeVoltageNowMv ?? 0;
    final powerW = state.chargePowerW ?? 0.0;
    // Xiaomi/MTK BMS gauges (e.g. bq28z610) report negative current_now while
    // charging and positive values while discharging.
    final isNetDrainingWhileCharging = isCharging && currentMa > 0;
    final isEffectivelyCharging = isCharging && !isNetDrainingWhileCharging;
    final isEffectivelyDischarging =
        isDischarging || isNetDrainingWhileCharging;

    final Color primaryColor;
    if (isBypassActive) {
      primaryColor = pc.warm;
    } else if (isCareSuspended || isEffectivelyCharging) {
      primaryColor = pc.live;
    } else {
      primaryColor = pc.accent;
    }

    final temp = state.batteryTempC ?? 0;
    final Color tempColor;
    if (temp >= 42) {
      tempColor = pc.hot;
    } else if (temp >= 35) {
      tempColor = pc.warm;
    } else {
      tempColor = pc.live;
    }

    final String statusBadgeText;
    if (isBypassActive) {
      statusBadgeText = hasHardwareBypass
          ? l10n.chargeBypassActive
          : l10n.batteryStatusFastCharge;
    } else if (isCareSuspended) {
      statusBadgeText = l10n.batteryStatusProtected(state.batteryCareLimitPct);
    } else if (isNetDrainingWhileCharging) {
      statusBadgeText = l10n.batteryMetricDrain;
    } else if (isCharging) {
      statusBadgeText = powerW >= 20.0
          ? l10n.batteryStatusTurboCharge
          : l10n.batteryStatusCharging;
    } else if (isFull) {
      statusBadgeText = l10n.batteryStatusFull;
    } else {
      statusBadgeText = l10n.batteryStatusDischarging;
    }

    final wattPrefix = isEffectivelyCharging
        ? '+'
        : (isEffectivelyDischarging ? '-' : '');
    final wattText = '$wattPrefix${powerW.abs().toStringAsFixed(2)} W';
    final est = _resolveEstimation(
      context,
      state,
      isCharging: isEffectivelyCharging,
      isBypassActive: isBypassActive,
      isCareSuspended: isCareSuspended,
      hasHardwareBypass: hasHardwareBypass,
    );

    final sparkData = powerHistory.length >= 2
        ? powerHistory
        : <double>[powerW.abs(), powerW.abs()];

    return MachinedPanel(
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top EV Cockpit Arc + Power Flow Sparkline
          DotMatrixLayer(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ArcGauge(
                    width: 132,
                    height: 114,
                    strokeWidth: 8.0,
                    ratio: (capacity / 100.0).clamp(0.03, 1.0),
                    activeColor: primaryColor,
                    markerRatio: state.batteryCareEnabled
                        ? (state.batteryCareLimitPct / 100.0).clamp(0.1, 0.99)
                        : null,
                    markerColor: isCareSuspended ? pc.live : cs.onSurface,
                    markerHaloColor: pc.panel,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 10, left: 16, right: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$capacity',
                                style: CockpitMono.style(
                                  context,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                '%',
                                style: CockpitMono.style(
                                  context,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            statusBadgeText,
                            style: CockpitMono.style(
                              context,
                              fontSize: 9.0,
                              fontWeight: FontWeight.w800,
                              color: primaryColor,
                            ),
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacing14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.currentPower.toUpperCase(),
                                style: CockpitMono.style(
                                  context,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            CockpitChip(
                              label: wattText,
                              backgroundColor:
                                  primaryColor.withValues(alpha: 0.14),
                              borderColor:
                                  primaryColor.withValues(alpha: 0.35),
                              foregroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (est.$1.isNotEmpty)
                          Text(
                            est.$1,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 12,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (est.$2 != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            est.$2!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: cs.onSurfaceVariant,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 8),
                        RecessedInset(
                          radius: 8,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: RepaintBoundary(
                            child: SizedBox(
                              width: double.infinity,
                              height: 22,
                              child: CustomPaint(
                                painter: _PowerSparklinePainter(
                                  watts: sparkData,
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom 4-Cell Electrical Telemetry Footer
          Divider(height: 1, color: pc.border),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _FooterMetricCell(
                    label: isEffectivelyCharging
                        ? l10n.batteryMetricCharge
                        : l10n.batteryMetricDrain,
                    value: '${currentMa.abs()} mA',
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: pc.border),
                Expanded(
                  child: _FooterMetricCell(
                    label: l10n.currentVoltage,
                    value: '${(voltageMv / 1000.0).toStringAsFixed(2)} V',
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: pc.border),
                Expanded(
                  child: _FooterMetricCell(
                    label: l10n.temperature,
                    value: '$temp°C',
                    valueColor: tempColor,
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: pc.border),
                Expanded(
                  child: _FooterMetricCell(
                    label: 'BMS',
                    value:
                        '${state.chargeCounterMah ?? state.chargeFullMah ?? 0} mAh',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  (String, String?) _resolveEstimation(
    BuildContext context,
    SystemState state, {
    required bool isCharging,
    required bool isBypassActive,
    required bool isCareSuspended,
    required bool hasHardwareBypass,
  }) {
    final l10n = context.l10n;

    if (isBypassActive) {
      return (
        hasHardwareBypass
            ? l10n.batteryBannerHwBypass
            : l10n.batteryBannerSmartFastCharge,
        null,
      );
    }

    if (isCareSuspended) {
      return (l10n.batteryBannerCareSuspended(state.batteryCareLimitPct), null);
    }

    final capacity = state.batteryCapacityPct ?? 50;
    final fullMah = state.chargeFullMah ?? (state.chargeDesignMah ?? 5000);
    final counterMah =
        state.chargeCounterMah ?? ((fullMah * capacity) / 100).round();
    final absCurrentMa = (state.chargeCurrentNowMa ?? 0).abs();

    if (isCharging) {
      if (capacity >= 100) {
        return (l10n.batteryBannerFullyCharged, null);
      }

      if (absCurrentMa > 150) {
        final remFullMah = (fullMah - counterMah).clamp(0, fullMah);
        final minToFull = ((remFullMah / absCurrentMa) * 60).round();

        int? minToCare;
        if (state.batteryCareEnabled && capacity < state.batteryCareLimitPct) {
          final careTargetMah =
              ((fullMah * state.batteryCareLimitPct) / 100).round();
          final remCareMah =
              (careTargetMah - counterMah).clamp(0, careTargetMah);
          minToCare = ((remCareMah / absCurrentMa) * 60).round();
        }

        if (minToCare != null && minToCare > 0) {
          return (
            minToCare >= 60
                ? l10n.batteryTimeToLimitHm(
                    minToCare ~/ 60,
                    minToCare % 60,
                    state.batteryCareLimitPct,
                  )
                : l10n.batteryTimeToLimitM(minToCare, state.batteryCareLimitPct),
            minToFull >= 60
                ? l10n.batteryTimeTo100Hm(minToFull ~/ 60, minToFull % 60)
                : l10n.batteryTimeTo100M(minToFull),
          );
        }

        return (
          minToFull >= 60
              ? l10n.batteryTimeToFullHm(minToFull ~/ 60, minToFull % 60)
              : l10n.batteryTimeToFullM(minToFull),
          '$absCurrentMa mA',
        );
      }
      return ('', null);
    }

    if (absCurrentMa > 30 && counterMah > 0) {
      final totalMinutes = ((counterMah / absCurrentMa) * 60).round();
      final hours = totalMinutes ~/ 60;
      final minutes = totalMinutes % 60;
      final timeText = hours > 0
          ? l10n.batteryRuntimeHm(hours, minutes)
          : l10n.batteryRuntimeM(minutes);

      return (timeText, l10n.batteryDrainMa(absCurrentMa));
    }

    return (l10n.batteryIdleDrain, null);
  }
}

class _FooterMetricCell extends StatelessWidget {
  const _FooterMetricCell({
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: CockpitMono.style(
              context,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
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
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PowerSparklinePainter extends CustomPainter {
  const _PowerSparklinePainter({
    required this.watts,
    required this.color,
  });

  final List<double> watts;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (watts.isEmpty) return;
    final series = watts.length >= 2 ? watts : <double>[watts.first, watts.first];
    var minV = series.reduce(math.min);
    var maxV = series.reduce(math.max);
    if ((maxV - minV).abs() < 0.5) {
      minV = (minV - 1.0).clamp(0.0, double.infinity);
      maxV = minV + 2.0;
    }

    final points = <Offset>[];
    final drawWidth = math.max(1.0, size.width - 4.0);
    final step = drawWidth / (series.length - 1);
    for (var i = 0; i < series.length; i++) {
      final x = i * step;
      final ratio = ((series[i] - minV) / (maxV - minV)).clamp(0.0, 1.0);
      final y = size.height - ratio * (size.height - 6) - 3;
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points.last.dx, points.last.dy);
    } else {
      for (var i = 1; i < points.length - 1; i++) {
        final midX = (points[i].dx + points[i + 1].dx) / 2;
        final midY = (points[i].dy + points[i + 1].dy) / 2;
        path.quadraticBezierTo(points[i].dx, points[i].dy, midX, midY);
      }
      path.lineTo(points.last.dx, points.last.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.01),
          ],
        ),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(
      points.last,
      2.5,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PowerSparklinePainter oldDelegate) =>
      oldDelegate.watts != watts || oldDelegate.color != color;
}
