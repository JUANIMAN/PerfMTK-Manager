import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';

/// Thermal & Charging bypass configuration card
class ChargeThermalCard extends StatelessWidget {
  final bool bypassChargeThrottle;
  final bool hardwareChargeBypass;
  final bool unlockFpsThermal;
  final int batteryTempLimit;
  final bool disableThermalServices;
  final int gentleChargeMa;
  final int bypassMinBattPct;
  final Color color;
  final bool hasChargeBypass;
  final bool hasHardwareBypass;
  final bool hasSmartFastCharge;

  final void Function({
    required bool bypassChargeThrottle,
    required bool hardwareChargeBypass,
    required bool unlockFpsThermal,
    required int batteryTempLimit,
    required bool disableThermalServices,
    required int gentleChargeMa,
    required int bypassMinBattPct,
  }) onChanged;

  const ChargeThermalCard({
    super.key,
    required this.bypassChargeThrottle,
    this.hardwareChargeBypass = false,
    required this.unlockFpsThermal,
    required this.batteryTempLimit,
    this.disableThermalServices = false,
    this.gentleChargeMa = 0,
    this.bypassMinBattPct = 20,
    required this.color,
    this.hasChargeBypass = true,
    this.hasHardwareBypass = false,
    this.hasSmartFastCharge = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final gentleOptions = [0, 500, 1000, 1500];

    void emit({
      bool? nextBypassThrottle,
      bool? nextHardwareBypass,
      bool? nextUnlockFps,
      int? nextTempLimit,
      bool? nextDisableThermal,
      int? nextGentleMa,
      int? nextMinBattPct,
    }) {
      onChanged(
        bypassChargeThrottle: nextBypassThrottle ?? bypassChargeThrottle,
        hardwareChargeBypass: nextHardwareBypass ?? hardwareChargeBypass,
        unlockFpsThermal: nextUnlockFps ?? unlockFpsThermal,
        batteryTempLimit: nextTempLimit ?? batteryTempLimit,
        disableThermalServices: nextDisableThermal ?? disableThermalServices,
        gentleChargeMa: nextGentleMa ?? gentleChargeMa,
        bypassMinBattPct: nextMinBattPct ?? bypassMinBattPct,
      );
    }

    return SectionCard(
      title: hasHardwareBypass
          ? context.l10n.thermalChargeTitle
          : context.l10n.thermalFastChargeTitle,
      icon: Icons.bolt_rounded,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hardware Charge Bypass & Turbo / Smart Fast Charge ─────────────
          if (hasChargeBypass) ...[
            if (hasHardwareBypass) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.hwChargeBypassTitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          hardwareChargeBypass
                              ? context.l10n.hwBypassActive
                              : context.l10n.hwBypassInactive,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: hardwareChargeBypass
                                ? color
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          context.l10n.hwChargeBypassDesc,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.3,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  CockpitSwitch(
                    key: const ValueKey('hw_charge_bypass_switch'),
                    value: hardwareChargeBypass,
                    activeColor: color,
                    semanticLabel: context.l10n.hwChargeBypassTitle,
                    onChanged: (v) {
                      emit(
                        nextHardwareBypass: v,
                        nextBypassThrottle: v ? false : bypassChargeThrottle,
                      );
                    },
                  ),
                ],
              ),
              if (hardwareChargeBypass) ...[
                const SizedBox(height: AppConstants.spacing12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.bypassMinBatt,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    CockpitChip(
                      label: '$bypassMinBattPct%',
                      backgroundColor: color.withValues(alpha: 0.12),
                      borderColor: color.withValues(alpha: 0.40),
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      radius: 7,
                      fontSize: 11,
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: color,
                    thumbColor: color,
                    inactiveTrackColor: context.perfColors.track,
                  ),
                  child: Slider(
                    value: bypassMinBattPct.toDouble().clamp(10, 50),
                    min: 10,
                    max: 50,
                    divisions: 8,
                    onChanged: (v) {
                      final nv = v.round();
                      if (nv != bypassMinBattPct) {
                        HapticFeedback.selectionClick();
                      }
                      emit(nextMinBattPct: nv);
                    },
                  ),
                ),
              ],
              if (hasSmartFastCharge) ...[
                const SizedBox(height: AppConstants.spacing16),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
                const SizedBox(height: AppConstants.spacing8),
              ],
            ],
            if (!hasHardwareBypass || hasSmartFastCharge) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.smartFastChargeTitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          bypassChargeThrottle
                              ? context.l10n.smartFastChargeActive
                              : context.l10n.smartFastChargeInactive,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: bypassChargeThrottle
                                ? color
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacing4),
                        Text(
                          context.l10n.smartFastChargeDesc,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.3,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                        ),
                        if (hasHardwareBypass) ...[
                          const SizedBox(height: AppConstants.spacing4),
                          Text(
                            context.l10n.chargeMutualExclusionHint,
                            style: TextStyle(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  CockpitSwitch(
                    key: const ValueKey('turbo_charge_switch'),
                    value: bypassChargeThrottle,
                    activeColor: color,
                    semanticLabel: context.l10n.smartFastChargeTitle,
                    onChanged: (v) {
                      emit(
                        nextBypassThrottle: v,
                        nextHardwareBypass: v ? false : hardwareChargeBypass,
                      );
                    },
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.spacing16),
            Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppConstants.spacing8),
          ],

          // ── Unlock FPS Thermal ───────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.unlockFpsThermal,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      unlockFpsThermal
                          ? context.l10n.unlockFpsActiveDesc
                          : context.l10n.unlockFpsInactiveDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: unlockFpsThermal ? color : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: unlockFpsThermal,
                activeColor: color,
                semanticLabel: context.l10n.unlockFpsThermal,
                onChanged: (v) => emit(nextUnlockFps: v),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Disable OEM Thermal Services ─────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.disableThermalServices,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing4),
                    Text(
                      context.l10n.disableThermalServicesDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: disableThermalServices
                            ? color
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              CockpitSwitch(
                value: disableThermalServices,
                activeColor: color,
                semanticLabel: context.l10n.disableThermalServices,
                onChanged: (v) => emit(nextDisableThermal: v),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Gentle Charging Current ──────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.gentleCharge,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: AppConstants.spacing4),
              Text(
                context.l10n.gentleChargeDesc,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.spacing8),
              Row(
                children: [
                  for (var i = 0; i < gentleOptions.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppConstants.spacing6),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final ma = gentleOptions[i];
                          final selected = gentleChargeMa == ma;
                          final label =
                              ma == 0 ? context.l10n.offOption : '${ma}mA';
                          final pc = context.perfColors;

                          return Semantics(
                            button: true,
                            selected: selected,
                            label: label,
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  if (gentleChargeMa != ma) {
                                    HapticFeedback.selectionClick();
                                  }
                                  emit(nextGentleMa: ma);
                                },
                                borderRadius: BorderRadius.circular(8),
                                splashColor: color.withValues(alpha: 0.12),
                                highlightColor: color.withValues(alpha: 0.05),
                                child: AnimatedContainer(
                                  duration: AppConstants.animationFast,
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppConstants.spacing8,
                                    horizontal: AppConstants.spacing4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? color.withValues(alpha: 0.14)
                                        : pc.panel,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selected ? color : pc.border,
                                      width: selected ? 1.3 : 1.0,
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      label,
                                      style: CockpitMono.style(
                                        context,
                                        fontSize: 11,
                                        fontWeight: selected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: selected
                                            ? color
                                            : cs.onSurfaceVariant,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing16),
          Divider(color: cs.outlineVariant.withValues(alpha: 0.5)),
          const SizedBox(height: AppConstants.spacing8),

          // ── Battery Safety Guard ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.batterySafetyGuard,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              CockpitChip(
                label: '$batteryTempLimit°C',
                backgroundColor: color.withValues(alpha: 0.12),
                borderColor: color.withValues(alpha: 0.40),
                foregroundColor: color,
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                radius: 7,
                fontSize: 11,
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              thumbColor: color,
              inactiveTrackColor: context.perfColors.track,
            ),
            child: Slider(
              value: batteryTempLimit.toDouble().clamp(40, 55),
              min: 40,
              max: 55,
              divisions: 15,
              onChanged: (v) => emit(nextTempLimit: v.round()),
            ),
          ),
        ],
      ),
    );
  }
}