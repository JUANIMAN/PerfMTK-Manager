import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Charge speed regulator with 4-detent step-sequencer buttons and an
/// always-visible hardware fader slider.
class ChargeSpeedCard extends StatefulWidget {
  final int currentLimitMa;
  final int? liveCurrentMa;
  final bool? isCharging;
  final bool isChanging;
  final ValueChanged<int> onLimitChanged;
  final bool embedded;

  const ChargeSpeedCard({
    super.key,
    required this.currentLimitMa,
    this.liveCurrentMa,
    this.isCharging,
    this.isChanging = false,
    required this.onLimitChanged,
    this.embedded = false,
  });

  @override
  State<ChargeSpeedCard> createState() => _ChargeSpeedCardState();
}

class _ChargeSpeedCardState extends State<ChargeSpeedCard> {
  late int _activeLimitMa;
  late double _sliderVal;

  @override
  void initState() {
    super.initState();
    _syncFromWidget(widget.currentLimitMa);
  }

  @override
  void didUpdateWidget(covariant ChargeSpeedCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentLimitMa != oldWidget.currentLimitMa) {
      setState(() => _syncFromWidget(widget.currentLimitMa));
    }
  }

  void _syncFromWidget(int ma) {
    _activeLimitMa = ma;
    _sliderVal = ma > 0 ? ma.toDouble().clamp(500.0, 6000.0) : 6000.0;
  }

  void _applyLimit(int ma) {
    HapticFeedback.selectionClick();
    setState(() => _syncFromWidget(ma));
    widget.onLimitChanged(ma);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final accent = pc.accent;
    final isUnlimited = _activeLimitMa <= 0;

    final content = Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.chargeSpeedRegulator,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppConstants.spacing8),
              if (widget.isChanging)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                )
              else
                CockpitChip(
                  label: isUnlimited
                      ? context.l10n.chargePresetTurboSub
                      : '$_activeLimitMa mA',
                  backgroundColor:
                      isUnlimited ? pc.chip : accent.withValues(alpha: 0.14),
                  borderColor:
                      isUnlimited ? pc.border : accent.withValues(alpha: 0.4),
                  foregroundColor: isUnlimited ? cs.onSurface : accent,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.chargeSpeedDesc,
            style: theme.textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          if (widget.liveCurrentMa != null &&
              widget.liveCurrentMa != 0 &&
              (widget.isCharging ?? widget.liveCurrentMa! > 0)) ...[
            const SizedBox(height: AppConstants.spacing8),
            CockpitChip(
              label: context.l10n.liveCurrentLabel(widget.liveCurrentMa!.abs()),
            ),
          ],

          const SizedBox(height: AppConstants.spacing12),

          // 4-Detent Step-Sequencer Selector
          Row(
            children: [
              Expanded(
                child: _DetentButton(
                  label: context.l10n.chargePresetTurbo,
                  selected: _activeLimitMa <= 0,
                  accent: accent,
                  onTap: widget.isChanging ? null : () => _applyLimit(0),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DetentButton(
                  label: '3.0A',
                  selected: _activeLimitMa == 3000,
                  accent: accent,
                  onTap: widget.isChanging ? null : () => _applyLimit(3000),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DetentButton(
                  label: '2.0A',
                  selected: _activeLimitMa == 2000,
                  accent: accent,
                  onTap: widget.isChanging ? null : () => _applyLimit(2000),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _DetentButton(
                  label: '1.0A',
                  selected: _activeLimitMa == 1000,
                  accent: accent,
                  onTap: widget.isChanging ? null : () => _applyLimit(1000),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacing10),

          // Hardware Fader Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              inactiveTrackColor: pc.track,
            ),
            child: Slider(
              value: _sliderVal,
              min: 500.0,
              max: 6000.0,
              divisions: 55,
              onChanged: widget.isChanging
                  ? null
                  : (v) {
                      final ma = (v / 100).round() * 100;
                      setState(() {
                        _sliderVal = ma.toDouble();
                        _activeLimitMa = ma >= 6000 ? 0 : ma;
                      });
                    },
              onChangeEnd: widget.isChanging
                  ? null
                  : (v) {
                      final ma = (v / 100).round() * 100;
                      _applyLimit(ma >= 6000 ? 0 : ma);
                    },
            ),
          ),

          // Tactile Ruler Scale Ticks
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final tick in const ['0.5A', '2.0A', '4.0A', '6.0A'])
                  Text(
                    tick,
                    style: CockpitMono.style(
                      context,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.embedded) return content;
    return MachinedPanel(radius: 20, child: content);
  }
}

class _DetentButton extends StatelessWidget {
  const _DetentButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? accent : pc.inset,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accent : pc.border,
            width: 1.0,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: CockpitMono.style(
              context,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : cs.onSurfaceVariant,
            ),
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
