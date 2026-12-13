import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/telemetry_history_provider.dart';
import 'package:manager/l10n/l10n.dart';

/// V3 Silicon Cockpit unified hardware telemetry panel:
/// Die matrix (real per-core frequencies), real SoC thermal oscilloscope,
/// GPU 240° arc tachometer + DRAM bandwidth split, and pipeline/power strip.
class HardwareTelemetryCard extends StatelessWidget {
  final SystemState state;
  final bool hasHardwareBypass;
  final DeviceConfig? deviceConfig;
  final TelemetryHistory? history;

  const HardwareTelemetryCard({
    super.key,
    required this.state,
    this.hasHardwareBypass = false,
    this.deviceConfig,
    this.history,
  });

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final hasCpu = state.cpuClusters.isNotEmpty;
    final hasSocTemp = state.socTempC != null;
    final hasGpuOrDram = state.gpuFreq.isNotEmpty || state.dramFreq.isNotEmpty;

    return MachinedPanel(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section A — Silicon Die Header
          _buildDieHeader(context),

          // Section B — Core Matrix & Cluster Readouts
          if (hasCpu) ...[
            Divider(height: 1, color: pc.border),
            _buildCoreMatrixSection(context),
          ],

          // Section C — Live SoC Thermal Oscilloscope
          if (hasSocTemp) ...[
            Divider(height: 1, color: pc.border),
            _buildOscilloscopeSection(context),
          ],

          // Section D — GPU Arc Tachometer + DRAM Bandwidth Split
          if (hasGpuOrDram) ...[
            Divider(height: 1, color: pc.border),
            _buildGpuDramSplit(context),
          ],

          // Section E — Real Pipeline / Power Rail Status Strip
          Divider(height: 1, color: pc.border),
          _buildPipelineStrip(context),
        ],
      ),
    );
  }

  Widget _buildDieHeader(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final policies = deviceConfig?.policies ?? const [];
    final archSummary = policies.isNotEmpty
        ? policies.map((p) => p.cpus.length).join('+')
        : state.socArch;
    final leftLabel = archSummary.isNotEmpty
        ? 'SILICON DIE · ${archSummary.toUpperCase()}'
        : context.l10n.cpuClustersHeader.toUpperCase();
    final rightReadout = state.uclamp.isNotEmpty
        ? _formatUclamp(state.uclamp)
        : (state.socName.isNotEmpty ? state.socName.toUpperCase() : '');

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing14,
        vertical: AppConstants.spacing10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              leftLabel,
              style: CockpitMono.style(
                context,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: cs.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (rightReadout.isNotEmpty) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                rightReadout,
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
          ],
        ],
      ),
    );
  }

  Widget _buildCoreMatrixSection(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final rawClusters = state.cpuClusters.split('|');
    final policies = deviceConfig?.policies ?? const [];

    // Expand clusters into per-core cells driven directly by cluster ratio.
    final coreEntries = <_CoreBarData>[];
    if (policies.isNotEmpty) {
      for (var cIdx = 0; cIdx < policies.length; cIdx++) {
        final pol = policies[cIdx];
        final mhz = cIdx < rawClusters.length
            ? TelemetryHistory.parseClusterMhz(rawClusters[cIdx])
            : null;
        final ratio = _calcClusterRatio(cIdx, policies.length, mhz);
        final alpha = cIdx == policies.length - 1
            ? 1.0
            : (cIdx > 0 ? 0.78 : 0.52);
        for (final cpuId in pol.cpus) {
          coreEntries.add(
            _CoreBarData(
              label: 'C$cpuId',
              ratio: ratio,
              color: pc.accent.withValues(alpha: alpha),
              isPrime: cIdx == policies.length - 1,
            ),
          );
        }
      }
    }
    if (coreEntries.isEmpty) {
      for (var i = 0; i < rawClusters.length; i++) {
        final mhz = TelemetryHistory.parseClusterMhz(rawClusters[i]);
        final ratio = _calcClusterRatio(i, rawClusters.length, mhz);
        final alpha = i == rawClusters.length - 1
            ? 1.0
            : (i > 0 ? 0.78 : 0.52);
        coreEntries.add(
          _CoreBarData(
            label: 'C$i',
            ratio: ratio,
            color: pc.accent.withValues(alpha: alpha),
            isPrime: i == rawClusters.length - 1,
          ),
        );
      }
    }

    return DotMatrixLayer(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing14),
        child: Column(
          children: [
            // Live core die bar matrix
            Row(
              children: [
                for (var i = 0; i < coreEntries.length; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Expanded(
                    child: SizedBox(
                      height: 72,
                      child: RecessedInset(
                        radius: 8,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 4,
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: pc.track.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                alignment: Alignment.bottomCenter,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: coreEntries[i].ratio.clamp(0.08, 1.0),
                                  ),
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedContainer(
                                    duration: AppConstants.animationFast,
                                    curve: Curves.easeOutCubic,
                                    decoration: BoxDecoration(
                                      color: coreEntries[i].color,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  builder: (_, heightFactor, bar) =>
                                      FractionallySizedBox(
                                    heightFactor: heightFactor,
                                    widthFactor: 1.0,
                                    child: bar,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              coreEntries[i].label,
                              style: CockpitMono.style(
                                context,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                                color: coreEntries[i].isPrime
                                    ? pc.accent
                                    : cs.onSurfaceVariant,
                              ),
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: AppConstants.spacing10),

            // Cluster readout strip
            Row(
              children: [
                for (var i = 0; i < rawClusters.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppConstants.spacing8),
                  Expanded(
                    child: RecessedInset(
                      radius: 11,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _clusterLabel(i, rawClusters.length),
                            style: CockpitMono.style(
                              context,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _cleanClusterFreq(rawClusters[i]),
                            style: CockpitMono.style(
                              context,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOscilloscopeSection(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final socTemp = state.socTempC!;
    final thermalEnabled = state.thermalState == ThermalState.enabled;

    final Color tempAccent;
    final String statusLabel;
    if (socTemp >= 70.0) {
      tempAccent = pc.hot;
      statusLabel = 'HOT';
    } else if (socTemp >= 55.0) {
      tempAccent = pc.warm;
      statusLabel = 'WARM';
    } else {
      tempAccent = pc.accent;
      statusLabel = 'OK';
    }

    final samples = history?.socTemps ?? const <double>[];
    final String? thermalSummary;
    if (samples.length >= 2) {
      final minT = samples.reduce(math.min);
      final maxT = samples.reduce(math.max);
      thermalSummary = 'MIN ${minT.round()}° · PEAK ${maxT.round()}°';
    } else {
      thermalSummary = null;
    }
    final subParts = <String>[
      ?thermalSummary,
      thermalEnabled ? 'Thermal OEM' : 'Thermal OFF',
    ];

    final tempsToPlot =
        samples.length >= 2 ? samples : <double>[socTemp, socTemp];
    final loadsToPlot = history?.cpuLoads ?? const <double>[];

    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacing14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.socSilicon.toUpperCase(),
                      style: CockpitMono.style(
                        context,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subParts.join(' · '),
                      style: CockpitMono.style(
                        context,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${socTemp.toStringAsFixed(0)}°C',
                    style: CockpitMono.style(
                      context,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    statusLabel,
                    style: CockpitMono.style(
                      context,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: tempAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing10),
          RecessedInset(
            radius: 12,
            dotMatrix: true,
            padding: const EdgeInsets.all(8),
            child: RepaintBoundary(
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: CustomPaint(
                  painter: _OscilloscopePainter(
                    temps: tempsToPlot,
                    loads: loadsToPlot,
                    accent: tempAccent,
                    gridColor: cs.onSurface.withValues(alpha: 0.08),
                    loadColor: cs.onSurface.withValues(alpha: 0.35),
                    dotRingColor: pc.inset,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGpuDramSplit(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final gpuRatio = _calcGpuRatio(state.gpuFreq);
    final gpuPct = (gpuRatio * 100).round();
    final dramRatio = _calcDramRatio(state.dramFreq);
    final dramPct = (dramRatio * 100).round();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left: GPU Arc Tachometer
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing14),
              child: Row(
                children: [
                  ArcGauge(
                    width: 56,
                    height: 48,
                    strokeWidth: 5.0,
                    ratio: gpuRatio,
                    activeColor: pc.accent,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '$gpuPct%',
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.l10n.gpuCore.toUpperCase(),
                          style: CockpitMono.style(
                            context,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _cleanFreq(state.gpuFreq),
                          style: CockpitMono.style(
                            context,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (state.displayFps != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${state.displayFps} Hz',
                            style: CockpitMono.style(
                              context,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          VerticalDivider(width: 1, thickness: 1, color: pc.border),

          // Right: DRAM Bandwidth Split
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          context.l10n.busDram.toUpperCase(),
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
                      Text(
                        '$dramPct%',
                        style: CockpitMono.style(
                          context,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _cleanFreq(state.dramFreq),
                    style: CockpitMono.style(
                      context,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 6,
                      width: double.infinity,
                      color: pc.track,
                      alignment: Alignment.centerLeft,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          end: dramRatio.clamp(0.08, 1.0),
                        ),
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: AnimatedContainer(
                          duration: AppConstants.animationNormal,
                          curve: Curves.easeOutCubic,
                          decoration: BoxDecoration(
                            color: pc.accent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        builder: (_, widthFactor, bar) => FractionallySizedBox(
                          widthFactor: widthFactor,
                          child: bar,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelineStrip(BuildContext context) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final hasVip = state.backgroundJailed || state.pinnedThreads.isNotEmpty;
    final phText = state.powerhookActive
        ? context.l10n.powerhookActive
        : (state.powerhookWrapped
            ? context.l10n.powerhookPassthrough
            : context.l10n.powerhookInactive);

    final Color ledColor;
    final String title;
    final String detail;

    if (hasVip) {
      ledColor = pc.live;
      title = 'VIP PIPELINE';
      final parts = <String>[
        if (state.backgroundJailed) 'BG Jailed',
        if (state.pinnedThreads.isNotEmpty)
          '${state.pinnedThreads.length} threads',
        phText,
      ];
      detail = parts.join(' · ');
    } else {
      ledColor = state.chargeBypass
          ? pc.warm
          : (state.thermalState == ThermalState.enabled ? pc.live : pc.warm);
      title = context.l10n.powerRail.toUpperCase();
      final powerLabel = state.chargeBypass
          ? (hasHardwareBypass
              ? context.l10n.directSilicon
              : context.l10n.smartFastChargeTelemetry)
          : (state.batteryCapacityPct != null
              ? context.l10n.batteryPct(state.batteryCapacityPct.toString())
              : context.l10n.batteryOk);
      final powerW = state.chargePowerW;
      final battTemp = state.batteryTempC;
      final railParts = <String>[
        powerLabel,
        if (powerW != null && powerW.abs() >= 0.05)
          '${powerW.abs().toStringAsFixed(1)}W',
        if (battTemp != null) '$battTemp°C',
        phText,
      ];
      detail = railParts.join(' · ');
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing14,
        vertical: AppConstants.spacing10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: ledColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: CockpitMono.style(
                  context,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              detail,
              style: CockpitMono.style(
                context,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatUclamp(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final minMatch = RegExp(
      r'min:\s*([0-9.]+|max)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    final maxMatch = RegExp(
      r'max:\s*([0-9.]+|max)',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (minMatch == null || maxMatch == null) return trimmed;

    int? parsePct(String token) {
      if (token.toLowerCase() == 'max') return 100;
      return double.tryParse(token)?.round().clamp(0, 100);
    }

    final minPct = parsePct(minMatch.group(1)!);
    final maxPct = parsePct(maxMatch.group(1)!);
    if (minPct == null || maxPct == null) return trimmed;
    return 'uClamp $minPct–$maxPct%';
  }

  // ── Helper Math & Formatters ───────────────────────────────────────────────
  String _clusterLabel(int index, int total) {
    final String base;
    if (total == 3) {
      base = index == 0 ? 'LITTLE' : (index == 1 ? 'MID' : 'PRIME');
    } else if (total == 2) {
      base = index == 0 ? 'LITTLE' : 'BIG';
    } else {
      base = 'CLUSTER $index';
    }

    if (deviceConfig != null && index < deviceConfig!.policies.length) {
      final cpus = deviceConfig!.policies[index].cpus;
      if (cpus.isNotEmpty) {
        final suffix = cpus.length == 1
            ? ' ${cpus.first}'
            : ' ${cpus.first}-${cpus.last}';
        return '$base$suffix';
      }
      return base;
    }

    if (total == 3) {
      if (index == 0) return 'LITTLE 0-3';
      if (index == 1) return 'MID 4-6';
      return 'PRIME 7';
    }
    return base;
  }

  String _cleanClusterFreq(String raw) {
    final clean = raw.trim();
    final colonIdx = clean.indexOf(':');
    final val = colonIdx != -1 ? clean.substring(colonIdx + 1).trim() : clean;
    if (val.endsWith('MHz')) {
      final numStr = val.replaceAll('MHz', '').trim();
      final mhz = int.tryParse(numStr);
      if (mhz != null && mhz >= 1000) {
        final ghz = mhz / 1000.0;
        return '${ghz.toStringAsFixed(2)} GHz';
      }
    }
    return val;
  }

  int? _parseFreqValue(String raw) => TelemetryHistory.parseClusterMhz(raw);

  double _calcClusterRatio(int index, int total, int? mhz) {
    if (mhz == null) return 0.5;
    if (deviceConfig != null && index < deviceConfig!.policies.length) {
      final p = deviceConfig!.policies[index];
      if (p.maxFreq > p.minFreq && p.maxFreq > 0) {
        final minMhz = p.minFreq / 1000.0;
        final maxMhz = p.maxFreq / 1000.0;
        final r = (mhz - minMhz) / (maxMhz - minMhz);
        return r.clamp(0.08, 1.0);
      }
    }
    final (minMhz, maxMhz) = switch (index) {
      0 => (480, 2200),
      1 => (400, 2850),
      2 => (400, 3400),
      _ => (400, 3000),
    };
    if (maxMhz <= minMhz) return 0.5;
    final r = (mhz - minMhz) / (maxMhz - minMhz);
    return r.clamp(0.08, 1.0);
  }

  double _calcGpuRatio(String raw) {
    final mhz = _parseFreqValue(raw);
    if (mhz == null) return 0.20;
    if (deviceConfig != null &&
        deviceConfig!.maxGpuFreqKhz > deviceConfig!.minGpuFreqKhz &&
        deviceConfig!.maxGpuFreqKhz > 0) {
      final minMhz = deviceConfig!.minGpuFreqKhz / 1000.0;
      final maxMhz = deviceConfig!.maxGpuFreqKhz / 1000.0;
      final r = (mhz - minMhz) / (maxMhz - minMhz);
      return r.clamp(0.12, 1.0);
    }
    const minMhz = 200;
    const maxMhz = 1400;
    final r = (mhz - minMhz) / (maxMhz - minMhz);
    return r.clamp(0.12, 1.0);
  }

  double _toDramMhz(int rawFreq) {
    if (rawFreq >= 1000000) return rawFreq / 1000000.0;
    if (rawFreq >= 10000) return rawFreq / 1000.0;
    return rawFreq.toDouble();
  }

  double _calcDramRatio(String raw) {
    final mhz = _parseFreqValue(raw);
    if (mhz == null) return 0.25;

    if (deviceConfig != null &&
        deviceConfig!.maxDramFreq > deviceConfig!.minDramFreq &&
        deviceConfig!.minDramFreq > 0) {
      final minMhz = _toDramMhz(deviceConfig!.minDramFreq);
      final maxMhz = _toDramMhz(deviceConfig!.maxDramFreq);
      if (maxMhz > minMhz && mhz <= maxMhz * 1.15) {
        final r = (mhz - minMhz) / (maxMhz - minMhz);
        return r.clamp(0.15, 1.0);
      }
    }

    final double minMhz;
    final double maxMhz;

    if (mhz > 4500) {
      minMhz = 800;
      maxMhz = 8533;
    } else if (mhz > 3200) {
      minMhz = 600;
      maxMhz = 4266;
    } else if (mhz > 2133) {
      minMhz = 400;
      maxMhz = 3200;
    } else {
      minMhz = 300;
      maxMhz = 2133;
    }

    final r = (mhz - minMhz) / (maxMhz - minMhz);
    return r.clamp(0.15, 1.0);
  }

  String _cleanFreq(String freq) {
    if (freq.isEmpty) return 'Auto';
    return freq.trim();
  }
}

class _CoreBarData {
  const _CoreBarData({
    required this.label,
    required this.ratio,
    required this.color,
    required this.isPrime,
  });

  final String label;
  final double ratio;
  final Color color;
  final bool isPrime;
}

class _OscilloscopePainter extends CustomPainter {
  const _OscilloscopePainter({
    required this.temps,
    required this.loads,
    required this.accent,
    required this.gridColor,
    required this.loadColor,
    required this.dotRingColor,
  });

  final List<double> temps;
  final List<double> loads;
  final Color accent;
  final Color gridColor;
  final Color loadColor;
  final Color dotRingColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Horizontal reference guides
    _drawDashedLine(
      canvas,
      Offset(0, size.height * 0.28),
      Offset(size.width, size.height * 0.28),
      gridColor,
      strokeWidth: 1.0,
    );
    _drawDashedLine(
      canvas,
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.62),
      gridColor,
      strokeWidth: 1.0,
    );

    if (loads.length >= 2) {
      final loadSeries = _buildSeries(
        loads,
        size,
        minVal: 10.0,
        maxVal: 100.0,
      );
      _drawDashedPath(canvas, loadSeries.path, loadColor, strokeWidth: 1.2);
    }

    if (temps.isNotEmpty) {
      final normalized =
          temps.length >= 2 ? temps : <double>[temps.first, temps.first];
      final tempSeries = _buildSeries(
        normalized,
        size,
        minVal: 28.0,
        maxVal: 75.0,
      );

      final fillPath = Path.from(tempSeries.path)
        ..lineTo(tempSeries.last.dx, size.height)
        ..lineTo(0, size.height)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height),
            [
              accent.withValues(alpha: 0.22),
              accent.withValues(alpha: 0.02),
            ],
          ),
      );

      canvas.drawPath(
        tempSeries.path,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      canvas.drawCircle(
        tempSeries.last,
        2.8,
        Paint()..color = accent,
      );
      canvas.drawCircle(
        tempSeries.last,
        2.8,
        Paint()
          ..color = dotRingColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  ({Path path, Offset last}) _buildSeries(
    List<double> values,
    Size size, {
    required double minVal,
    required double maxVal,
  }) {
    final points = <Offset>[];
    final drawWidth = math.max(1.0, size.width - 3.0);
    final step = drawWidth / (values.length - 1);
    final range = (maxVal - minVal).clamp(1.0, 200.0);
    for (var i = 0; i < values.length; i++) {
      final x = i * step;
      final clamped = values[i].clamp(minVal, maxVal);
      final y = size.height -
          ((clamped - minVal) / range) * (size.height - 10) -
          5;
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
    return (path: path, last: points.last);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    required double strokeWidth,
  }) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
    _drawDashedPath(canvas, path, color, strokeWidth: strokeWidth);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Color color, {
    required double strokeWidth,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + 3.5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += 7.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OscilloscopePainter oldDelegate) =>
      oldDelegate.temps != temps ||
      oldDelegate.loads != loads ||
      oldDelegate.accent != accent ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.loadColor != loadColor ||
      oldDelegate.dotRingColor != dotRingColor;
}
