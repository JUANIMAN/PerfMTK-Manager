import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/perf_config/presentation/widgets/section_card.dart';
import 'package:manager/l10n/l10n.dart';

/// Card for configuring scheduler CPU frequency transition rate limits.
class RateLimitsCard extends StatelessWidget {
  final List<int> downRateLimitUs;
  final List<int> upRateLimitUs;
  final List<CpuPolicy> policies;
  final Color color;
  final void Function(List<int> down, List<int> up) onChanged;

  const RateLimitsCard({
    super.key,
    required this.downRateLimitUs,
    required this.upRateLimitUs,
    required this.policies,
    required this.color,
    required this.onChanged,
  });

  static const _presets = <({int up, int down, String label})>[
    (up: 500, down: 2000, label: '↑0.5 ↓2ms'),
    (up: 500, down: 5000, label: '↑0.5 ↓5ms'),
    (up: 1000, down: 10000, label: '↑1 ↓10ms'),
    (up: 2000, down: 20000, label: '↑2 ↓20ms'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    final count = policies.isNotEmpty
        ? policies.length
        : downRateLimitUs.length;

    // Ensure lists are at least `count` long (broadcast last value if needed).
    List<int> pad(List<int> src) {
      if (src.isEmpty) return List.filled(count, 1000);
      if (src.length >= count) return src.take(count).toList();
      return [...src, ...List.filled(count - src.length, src.last)];
    }

    final downs = pad(downRateLimitUs);
    final ups = pad(upRateLimitUs);

    return SectionCard(
      title: context.l10n.rateLimits,
      icon: Icons.timer_outlined,
      color: color,
      initiallyExpanded: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) Divider(height: 24, color: pc.border),
            Builder(
              builder: (context) {
                final clusterColor = pc.clusterAccent(i, count);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (i < policies.length) ...[
                      Row(
                        children: [
                          CockpitChip(
                            label: policies[i].clusterName.toUpperCase(),
                            backgroundColor:
                                clusterColor.withValues(alpha: 0.12),
                            borderColor:
                                clusterColor.withValues(alpha: 0.35),
                            foregroundColor: clusterColor,
                            radius: 7,
                            fontSize: 10,
                          ),
                          const SizedBox(width: AppConstants.spacing8),
                          Text(
                            policies[i].cpuLabel,
                            style: CockpitMono.style(
                              context,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: RateField(
                            label: context.l10n.downRateLimit,
                            hint: '10000',
                            value: downs[i],
                            color: clusterColor,
                            onChanged: (v) {
                              final nd = List<int>.from(downs)..[i] = v;
                              onChanged(nd, ups);
                            },
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacing10),
                        Expanded(
                          child: RateField(
                            label: context.l10n.upRateLimit,
                            hint: '1000',
                            value: ups[i],
                            color: clusterColor,
                            onChanged: (v) {
                              final nu = List<int>.from(ups)..[i] = v;
                              onChanged(downs, nu);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Row(
                      children: [
                        for (var p = 0; p < _presets.length; p++) ...[
                          if (p > 0) const SizedBox(width: 6),
                          Expanded(
                            child: _RatePresetChip(
                              label: _presets[p].label,
                              selected: ups[i] == _presets[p].up &&
                                  downs[i] == _presets[p].down,
                              color: clusterColor,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final nd = List<int>.from(downs)
                                  ..[i] = _presets[p].down;
                                final nu = List<int>.from(ups)
                                  ..[i] = _presets[p].up;
                                onChanged(nd, nu);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _RatePresetChip extends StatelessWidget {
  const _RatePresetChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : pc.panel,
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
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? color : cs.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RateField extends StatefulWidget {
  final String label;
  final String hint;
  final int value;
  final Color color;
  final ValueChanged<int> onChanged;

  const RateField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  State<RateField> createState() => _RateFieldState();
}

class _RateFieldState extends State<RateField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
    _focus = FocusNode();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit();
    });
  }

  @override
  void didUpdateWidget(RateField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !_focus.hasFocus) {
      _ctrl.text = widget.value.toString();
    }
  }

  void _commit() {
    final v = int.tryParse(_ctrl.text);
    if (v != null && v != widget.value) widget.onChanged(v);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _ctrl,
          focusNode: _focus,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: CockpitMono.style(
            context,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: CockpitMono.style(
              context,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            suffixText: 'µs',
            suffixStyle: CockpitMono.style(
              context,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
            filled: true,
            isDense: true,
            fillColor: pc.inset,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spacing10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: pc.border, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: pc.border, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: widget.color, width: 1.4),
            ),
          ),
          onSubmitted: (_) => _commit(),
        ),
      ],
    );
  }
}
