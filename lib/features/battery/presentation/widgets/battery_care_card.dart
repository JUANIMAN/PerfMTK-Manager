import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

class BatteryCareCard extends StatefulWidget {
  final bool isEnabled;
  final int limitPct;
  final bool isSuspended;
  final int? currentCapacity;
  final bool isChanging;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onLimitChanged;
  final bool embedded;

  const BatteryCareCard({
    super.key,
    required this.isEnabled,
    required this.limitPct,
    required this.isSuspended,
    this.currentCapacity,
    this.isChanging = false,
    required this.onToggle,
    required this.onLimitChanged,
    this.embedded = false,
  });

  @override
  State<BatteryCareCard> createState() => _BatteryCareCardState();
}

class _BatteryCareCardState extends State<BatteryCareCard> {
  static const List<int> _presetLimits = [75, 80, 85, 90];
  late int _draftLimitPct;

  @override
  void initState() {
    super.initState();
    _draftLimitPct = widget.limitPct;
  }

  @override
  void didUpdateWidget(covariant BatteryCareCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.limitPct != oldWidget.limitPct) {
      _draftLimitPct = widget.limitPct;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    final primaryColor = widget.isEnabled
        ? (widget.isSuspended ? pc.live : pc.accent)
        : cs.onSurfaceVariant;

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
                      context.l10n.batteryCareTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getStatusSubtitle(context),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            widget.isSuspended ? pc.live : cs.onSurfaceVariant,
                        fontWeight: widget.isSuspended
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.l10n.batteryCareDesc,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spacing10),
              if (widget.isChanging)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                CockpitSwitch(
                  value: widget.isEnabled,
                  activeColor: primaryColor,
                  semanticLabel: context.l10n.batteryCareTitle,
                  onChanged: widget.onToggle,
                ),
            ],
          ),

          AnimatedSize(
            duration: AppConstants.animationNormal,
            curve: Curves.easeOutCubic,
            child: widget.isEnabled
                ? Padding(
                    padding: const EdgeInsets.only(top: AppConstants.spacing12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: primaryColor,
                                  thumbColor: primaryColor,
                                  inactiveTrackColor: pc.track,
                                ),
                                child: Slider(
                                  value: _draftLimitPct
                                      .toDouble()
                                      .clamp(50.0, 95.0),
                                  min: 50.0,
                                  max: 95.0,
                                  divisions: 45,
                                  onChanged: !widget.isChanging
                                      ? (v) => setState(
                                            () => _draftLimitPct = v.round(),
                                          )
                                      : null,
                                  onChangeEnd: !widget.isChanging
                                      ? (v) {
                                          HapticFeedback.selectionClick();
                                          final rounded = v.round();
                                          setState(
                                            () => _draftLimitPct = rounded,
                                          );
                                          widget.onLimitChanged(rounded);
                                        }
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacing8),
                            SizedBox(
                              width: 42,
                              child: Text(
                                '$_draftLimitPct%',
                                textAlign: TextAlign.right,
                                style: CockpitMono.style(
                                  context,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacing6),
                        Row(
                          children: [
                            for (var i = 0; i < _presetLimits.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(
                                child: _CarePresetButton(
                                  label: '${_presetLimits[i]}%',
                                  selected: _draftLimitPct == _presetLimits[i],
                                  accent: primaryColor,
                                  onTap: !widget.isChanging
                                      ? () {
                                          HapticFeedback.selectionClick();
                                          setState(
                                            () => _draftLimitPct =
                                                _presetLimits[i],
                                          );
                                          widget.onLimitChanged(
                                            _presetLimits[i],
                                          );
                                        }
                                      : null,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );

    if (widget.embedded) return content;
    return MachinedPanel(radius: 20, child: content);
  }

  String _getStatusSubtitle(BuildContext context) {
    if (!widget.isEnabled) {
      return context.l10n.batteryCareNormal;
    }
    if (widget.isSuspended) {
      final capStr = widget.currentCapacity != null
          ? ' (${widget.currentCapacity}%)'
          : '';
      return '${context.l10n.batteryCareSuspended}$capStr';
    }
    return '${context.l10n.batteryCareLimit}: ${widget.limitPct}%';
  }
}

class _CarePresetButton extends StatelessWidget {
  const _CarePresetButton({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        padding: const EdgeInsets.symmetric(vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? accent : pc.inset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accent : pc.border,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: CockpitMono.style(
            context,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
