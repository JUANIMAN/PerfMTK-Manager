import 'package:material_ui/material_ui.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

class ThermalSwitch extends StatelessWidget {
  final bool isEnabled;
  final bool isChanging;
  final ValueChanged<bool> onChanged;
  final bool embedded;

  const ThermalSwitch({
    super.key,
    required this.isEnabled,
    this.isChanging = false,
    required this.onChanged,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pc = context.perfColors;
    final activeColor = isEnabled ? pc.live : pc.warm;

    final content = Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.thermalControl,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEnabled
                      ? context.l10n.thermalOemActive
                      : context.l10n.thermalThrottlingDisabled,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: activeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEnabled
                      ? context.l10n.thermalOemActiveDesc
                      : context.l10n.thermalThrottlingDisabledDesc,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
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
              semanticLabel: context.l10n.thermalControl,
              onChanged: onChanged,
            ),
        ],
      ),
    );

    if (embedded) return content;
    return MachinedPanel(radius: 20, child: content);
  }
}
