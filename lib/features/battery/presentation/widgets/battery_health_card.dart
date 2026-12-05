import 'package:flutter/material.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 BMS Cell Longevity Panel with 10-segment SOH hardware bar.
class BatteryHealthCard extends StatefulWidget {
  final SystemState state;
  final bool initiallyExpanded;

  const BatteryHealthCard({
    super.key,
    required this.state,
    this.initiallyExpanded = true,
  });

  @override
  State<BatteryHealthCard> createState() => _BatteryHealthCardState();
}

class _BatteryHealthCardState extends State<BatteryHealthCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final l10n = context.l10n;
    final state = widget.state;

    final cycles = state.batteryCycleCount ?? 0;
    final soh = state.batterySohPct ??
        (cycles > 0 ? (100 - (cycles * 0.028)).clamp(50, 100).round() : 100);
    final fullMah = state.chargeFullMah ?? 4900;
    final designMah = state.chargeDesignMah ?? 5000;
    final counterMah = state.chargeCounterMah ??
        ((fullMah * (state.batteryCapacityPct ?? 50)) / 100).round();

    final Color healthColor;
    final String healthStatusText;
    if (soh >= 85) {
      healthColor = pc.live;
      healthStatusText = l10n.batteryHealthExcellent;
    } else if (soh >= 75) {
      healthColor = pc.accent;
      healthStatusText = l10n.batteryHealthGoodCond;
    } else if (soh >= 65) {
      healthColor = pc.warm;
      healthStatusText = l10n.batteryHealthModerateWear;
    } else {
      healthColor = pc.hot;
      healthStatusText = l10n.batteryHealthSignificantWear;
    }

    final filledSegments = ((soh / 100.0) * 10).clamp(0.0, 10.0);

    return MachinedPanel(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.batteryHealthTitle.toUpperCase(),
                          style: CockpitMono.style(
                            context,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cycles > 0
                                ? '$soh% SOH · $cycles cycles'
                                : '$soh% SOH',
                            style: CockpitMono.style(
                              context,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0.0,
                            duration: AppConstants.animationFast,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing10),
                  // 10-Segment BMS Longevity Bar
                  Row(
                    children: [
                      for (var i = 0; i < 10; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: _segmentColor(
                                i,
                                filledSegments,
                                healthColor,
                                pc.track,
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacing8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '$healthStatusText ($soh%)',
                          style: CockpitMono.style(
                            context,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: healthColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$fullMah / $designMah mAh',
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          AnimatedSize(
            duration: AppConstants.animationNormal,
            curve: Curves.easeOutCubic,
            child: _expanded
                ? Column(
                    children: [
                      Divider(height: 1, color: pc.border),
                      Padding(
                        padding: const EdgeInsets.all(AppConstants.spacing12),
                        child: Row(
                          children: [
                            Expanded(
                              child: _BmsStatCell(
                                label: l10n.batteryActualCapacity,
                                value: '$fullMah mAh',
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _BmsStatCell(
                                label: l10n.batteryDesignCapacity,
                                value: '$designMah mAh',
                                badge: l10n.batteryDesignBadge,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _BmsStatCell(
                                label: l10n.storedEnergy,
                                value: '$counterMah mAh',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Color _segmentColor(
    int idx,
    double filledSegments,
    Color healthColor,
    Color trackColor,
  ) {
    if (idx + 1 <= filledSegments) return healthColor;
    if (idx < filledSegments) return healthColor.withValues(alpha: 0.55);
    return trackColor;
  }
}

class _BmsStatCell extends StatelessWidget {
  const _BmsStatCell({
    required this.label,
    required this.value,
    this.badge,
  });

  final String label;
  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return RecessedInset(
      radius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: CockpitMono.style(
                    context,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 4),
                Text(
                  badge!,
                  style: CockpitMono.style(
                    context,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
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
