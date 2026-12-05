import 'package:flutter/material.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

class ChargeBypassCard extends StatelessWidget {
  final bool isEnabled;
  final bool hasHardwareBypass;
  final int? batteryTempC;
  final int safetyLimitC;
  final bool isChanging;
  final ValueChanged<bool> onChanged;
  final bool embedded;

  const ChargeBypassCard({
    super.key,
    required this.isEnabled,
    this.hasHardwareBypass = false,
    this.batteryTempC,
    this.safetyLimitC = 48,
    this.isChanging = false,
    required this.onChanged,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final activeColor = pc.warm;

    final title = hasHardwareBypass
        ? context.l10n.hwChargeBypassTitle
        : context.l10n.smartFastChargeTitle;
    final statusText = isChanging
        ? context.l10n.applying
        : (isEnabled
            ? (hasHardwareBypass
                ? context.l10n.hwBypassActive
                : context.l10n.smartFastChargeActive)
            : (hasHardwareBypass
                ? context.l10n.hwBypassInactive
                : context.l10n.smartFastChargeInactive));
    final desc = hasHardwareBypass
        ? context.l10n.hwChargeBypassDesc
        : context.l10n.smartFastChargeDesc;

    final content = Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isEnabled ? activeColor : cs.onSurfaceVariant,
                        fontWeight:
                            isEnabled ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacing10),
              if (isChanging)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(activeColor),
                  ),
                )
              else
                CockpitSwitch(
                  value: isEnabled,
                  activeColor: activeColor,
                  semanticLabel: title,
                  onChanged: onChanged,
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing6),
          Text(desc, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppConstants.spacing10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              CockpitChip(
                icon: Icons.security_rounded,
                label: '${context.l10n.safetyGuardLimit}: $safetyLimitC°C',
                foregroundColor: cs.onSurface,
              ),
              CockpitChip(
                icon: Icons.thermostat_rounded,
                label: batteryTempC != null
                    ? '${context.l10n.batteryTemp}: $batteryTempC°C'
                    : '${context.l10n.batteryTemp}: --',
                foregroundColor: cs.onSurface,
              ),
            ],
          ),
        ],
      ),
    );

    if (embedded) return content;
    return MachinedPanel(radius: 20, child: content);
  }
}
