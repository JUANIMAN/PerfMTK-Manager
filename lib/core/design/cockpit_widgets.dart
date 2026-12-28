import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/perf_colors.dart';

/// Helper for crisp monospace instrumentation typography with tabular figures.
abstract final class CockpitMono {
  static TextStyle style(
    BuildContext context, {
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    final base = Theme.of(context).textTheme.labelSmall;
    return (base ?? const TextStyle()).copyWith(
      fontFamily: 'JetBrainsMono',
      fontFamilyFallback: const ['monospace'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontVariations: [FontVariation('wght', fontWeight.value.toDouble())],
    );
  }
}

/// Calibrated 10px dot-matrix background texture matching hardware canvas.
class DotMatrixPainter extends CustomPainter {
  const DotMatrixPainter({
    required this.color,
    this.spacing = 10.0,
    this.radius = 0.85,
  });

  final Color color;
  final double spacing;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;

    for (double y = spacing * 0.5; y < size.height; y += spacing) {
      for (double x = spacing * 0.5; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotMatrixPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spacing != spacing ||
      oldDelegate.radius != radius;
}

/// Lightweight dot-matrix backdrop layer wrapped in its own [RepaintBoundary].
class DotMatrixLayer extends StatelessWidget {
  const DotMatrixLayer({
    super.key,
    required this.child,
    this.spacing = 10.0,
  });

  final Widget child;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    return RepaintBoundary(
      child: CustomPaint(
        painter: DotMatrixPainter(color: pc.dotMatrix, spacing: spacing),
        child: child,
      ),
    );
  }
}

/// Machined hardware panel with 1px hairline border, top specular highlight lip,
/// and subtle depth shadow without generic neon glow.
class MachinedPanel extends StatelessWidget {
  const MachinedPanel({
    super.key,
    required this.child,
    this.radius = 20.0,
    this.color,
    this.borderColor,
    this.borderWidth = 1.0,
    this.padding,
    this.dotMatrix = false,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry? padding;
  final bool dotMatrix;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final isDark = context.isDarkMode;
    final bg = color ?? pc.panel;
    final border = borderColor ?? pc.border;

    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (dotMatrix) {
      content = DotMatrixLayer(child: content);
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border, width: borderWidth),
        boxShadow: isDark
            ? const [
                BoxShadow(
                  color: Color(0x59000000),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x0E0F0F14),
                  blurRadius: 14,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - borderWidth).clamp(0, radius)),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 1.0,
              child: ColoredBox(color: pc.specularLip),
            ),
            content,
          ],
        ),
      ),
    );
  }
}

/// Recessed instrument well inside a [MachinedPanel].
class RecessedInset extends StatelessWidget {
  const RecessedInset({
    super.key,
    required this.child,
    this.radius = 12.0,
    this.color,
    this.borderColor,
    this.padding,
    this.dotMatrix = false,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final bool dotMatrix;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    if (dotMatrix) {
      content = DotMatrixLayer(child: content);
    }

    return Container(
      decoration: BoxDecoration(
        color: color ?? pc.inset,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? pc.border, width: 1.0),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius - 1).clamp(0, radius)),
        child: content,
      ),
    );
  }
}

/// Crisp rectangular-rounded hardware status chip with optional LED dot or icon.
class CockpitChip extends StatelessWidget {
  const CockpitChip({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.dotColor,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
    this.radius = 8.0,
    this.fontSize = 10.5,
  });

  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final Color? dotColor;
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final fg = foregroundColor ?? cs.onSurface;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? pc.chip,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? pc.border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: CockpitMono.style(
                context,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Monospace uppercase section header with optional right-aligned status widget.
class CockpitSectionHeader extends StatelessWidget {
  const CockpitSectionHeader({
    super.key,
    required this.title,
    this.color,
    this.trailing,
  });

  final String title;
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            title,
            style: CockpitMono.style(
              context,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: color ?? cs.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

/// Tactile machined hardware rocker switch (44x24, radius 6) matching V3 spec.
class CockpitSwitch extends StatelessWidget {
  const CockpitSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final accent = activeColor ?? pc.accent;
    final enabled = onChanged != null;

    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.45,
        child: GestureDetector(
          onTap: enabled
              ? () {
                  HapticFeedback.mediumImpact();
                  onChanged!(!value);
                }
              : null,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              width: 44,
              height: 24,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? accent : pc.track,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value ? accent : pc.border,
                  width: 1.0,
                ),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x38000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vector 240-degree sweep arc gauge (EV / GPU tachometer) with optional calibrated threshold notch.
class ArcGauge extends StatelessWidget {
  const ArcGauge({
    super.key,
    required this.ratio,
    required this.activeColor,
    this.trackColor,
    this.strokeWidth = 6.0,
    this.width = 64.0,
    this.height = 56.0,
    this.markerRatio,
    this.markerColor,
    this.markerHaloColor,
    this.child,
  });

  final double ratio;
  final Color activeColor;
  final Color? trackColor;
  final double strokeWidth;
  final double width;
  final double height;
  final double? markerRatio;
  final Color? markerColor;
  final Color? markerHaloColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: ratio.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: child != null ? Center(child: child) : null,
          builder: (_, animatedRatio, builtChild) => CustomPaint(
            painter: _ArcGaugePainter(
              ratio: animatedRatio,
              activeColor: activeColor,
              trackColor: trackColor ?? pc.track,
              strokeWidth: strokeWidth,
              markerRatio: markerRatio?.clamp(0.0, 1.0),
              markerColor: markerColor,
              markerHaloColor: markerHaloColor,
            ),
            child: builtChild,
          ),
        ),
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  const _ArcGaugePainter({
    required this.ratio,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
    this.markerRatio,
    this.markerColor,
    this.markerHaloColor,
  });

  final double ratio;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;
  final double? markerRatio;
  final Color? markerColor;
  final Color? markerHaloColor;

  static const double _startAngle = 150.0 * math.pi / 180.0;
  static const double _sweepAngle = 240.0 * math.pi / 180.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final radius =
        (math.min(size.width, size.height) - strokeWidth) * 0.48;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, _startAngle, _sweepAngle, false, trackPaint);

    if (ratio > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        _startAngle,
        _sweepAngle * ratio.clamp(0.02, 1.0),
        false,
        activePaint,
      );
    }

    if (markerRatio != null) {
      final angle = _startAngle + _sweepAngle * markerRatio!.clamp(0.0, 1.0);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final inner = Offset(
        center.dx + (radius - strokeWidth * 0.72) * cosA,
        center.dy + (radius - strokeWidth * 0.72) * sinA,
      );
      final outer = Offset(
        center.dx + (radius + strokeWidth * 0.72) * cosA,
        center.dy + (radius + strokeWidth * 0.72) * sinA,
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = markerHaloColor ?? const Color(0x88000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = markerColor ?? Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter oldDelegate) =>
      oldDelegate.ratio != ratio ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.markerRatio != markerRatio ||
      oldDelegate.markerColor != markerColor ||
      oldDelegate.markerHaloColor != markerHaloColor;
}

/// Machined square 34x34 bordered icon button matching V3 cockpit app bar chrome.
class CockpitIconButton extends StatelessWidget {
  const CockpitIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed != null ? 1.0 : 0.4,
        child: Material(
          color: pc.panel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
            side: BorderSide(color: pc.border, width: 1.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(
                icon,
                size: 17,
                color: iconColor ?? cs.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hardware Braun/TE tactile vertical fader thumb for Material [Slider].
class HwFaderThumbShape extends SliderComponentShape {
  const HwFaderThumbShape({
    required this.ringColor,
    this.width = 14.0,
    this.height = 20.0,
    this.radius = 4.0,
  });

  final Color ringColor;
  final double width;
  final double height;
  final double radius;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => Size(width, height);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final rect = Rect.fromCenter(center: center, width: width, height: height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.drawRRect(
      rrect.shift(const Offset(0, 1.5)),
      Paint()..color = const Color(0x52000000),
    );

    final fillColor = sliderTheme.thumbColor ?? const Color(0xFF4A9EFF);
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }
}

/// Friendly setting title paired inline with its small monospace kernel key tag.
class CockpitKernelTitle extends StatelessWidget {
  const CockpitKernelTitle({
    super.key,
    required this.title,
    required this.kernelKey,
  });

  final String title;
  final String kernelKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: cs.onSurface,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
          decoration: BoxDecoration(
            color: pc.inset,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: pc.border, width: 0.8),
          ),
          child: Text(
            kernelKey,
            style: CockpitMono.style(
              context,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// V3 machined segmented option row with crisp panel borders and accent active state.
class CockpitSegmentedRow<T> extends StatelessWidget {
  const CockpitSegmentedRow({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.color,
    required this.onChanged,
  });

  final List<({T value, String label, IconData icon})> options;
  final T selectedValue;
  final Color color;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _CockpitSegmentButton<T>(
              icon: options[i].icon,
              label: options[i].label,
              selected: options[i].value == selectedValue,
              color: color,
              pc: pc,
              cs: cs,
              theme: theme,
              onTap: () {
                if (options[i].value != selectedValue) {
                  HapticFeedback.selectionClick();
                }
                onChanged(options[i].value);
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _CockpitSegmentButton<T> extends StatelessWidget {
  const _CockpitSegmentButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.pc,
    required this.cs,
    required this.theme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final PerfColors pc;
  final ColorScheme cs;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : pc.panel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? color : pc.border,
                width: selected ? 1.4 : 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? color : cs.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? color : cs.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
