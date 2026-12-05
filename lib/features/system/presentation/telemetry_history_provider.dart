import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/features/perf_config/data/device_config.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/system_provider.dart';

/// Rolling ring buffer of real hardware telemetry snapshots observed from
/// [systemStateProvider] (SoC temperature °C, mean CPU frequency ratio 0..100,
/// and signed battery/board power flow in W).
class TelemetryHistory {
  const TelemetryHistory({
    this.socTemps = const [],
    this.cpuLoads = const [],
    this.powerWatts = const [],
  });

  static const int maxSamples = 16;

  final List<double> socTemps;
  final List<double> cpuLoads;
  final List<double> powerWatts;

  TelemetryHistory append(
    SystemState sys, {
    DeviceConfig? deviceConfig,
  }) {
    final nextTemps = List<double>.from(socTemps);
    if (sys.socTempC != null) {
      nextTemps.add(sys.socTempC!);
      if (nextTemps.length > maxSamples) {
        nextTemps.removeAt(0);
      }
    }

    final loadPct = computeMeanClusterLoadPct(sys.cpuClusters, deviceConfig);
    final nextLoads = List<double>.from(cpuLoads);
    if (loadPct != null) {
      nextLoads.add(loadPct);
      if (nextLoads.length > maxSamples) {
        nextLoads.removeAt(0);
      }
    }

    final nextWatts = List<double>.from(powerWatts);
    if (sys.chargePowerW != null) {
      nextWatts.add(sys.chargePowerW!.abs());
      if (nextWatts.length > maxSamples) {
        nextWatts.removeAt(0);
      }
    }

    return TelemetryHistory(
      socTemps: List.unmodifiable(nextTemps),
      cpuLoads: List.unmodifiable(nextLoads),
      powerWatts: List.unmodifiable(nextWatts),
    );
  }

  /// Mean CPU cluster frequency ratio (0..100) across clusters present in [raw].
  static double? computeMeanClusterLoadPct(
    String raw,
    DeviceConfig? deviceConfig,
  ) {
    if (raw.trim().isEmpty) return null;
    final parts = raw.split('|');
    if (parts.isEmpty) return null;

    double sumRatio = 0.0;
    int count = 0;

    for (var i = 0; i < parts.length; i++) {
      final mhz = parseClusterMhz(parts[i]);
      if (mhz == null) continue;

      double minMhz;
      double maxMhz;
      if (deviceConfig != null && i < deviceConfig.policies.length) {
        final pol = deviceConfig.policies[i];
        if (pol.maxFreq > pol.minFreq && pol.maxFreq > 0) {
          minMhz = pol.minFreq / 1000.0;
          maxMhz = pol.maxFreq / 1000.0;
        } else {
          (minMhz, maxMhz) = _fallbackBounds(i);
        }
      } else {
        (minMhz, maxMhz) = _fallbackBounds(i);
      }

      if (maxMhz <= minMhz) continue;
      final ratio = ((mhz - minMhz) / (maxMhz - minMhz)).clamp(0.05, 1.0);
      sumRatio += ratio * 100.0;
      count++;
    }

    if (count == 0) return null;
    return (sumRatio / count).clamp(0.0, 100.0);
  }

  static (double, double) _fallbackBounds(int index) => switch (index) {
        0 => (480.0, 2200.0),
        1 => (400.0, 2850.0),
        2 => (400.0, 3400.0),
        _ => (400.0, 3000.0),
      };

  static int? parseClusterMhz(String raw) {
    final clean = raw.trim();
    final colonIdx = clean.indexOf(':');
    final val = colonIdx != -1 ? clean.substring(colonIdx + 1).trim() : clean;
    final numStr = val.replaceAll('MHz', '').replaceAll('GHz', '').trim();
    final parsed = double.tryParse(numStr);
    if (parsed == null) return null;
    if (val.contains('GHz') || parsed < 10) {
      return (parsed * 1000).round();
    }
    return parsed.round();
  }
}

class TelemetryHistoryNotifier extends Notifier<TelemetryHistory> {
  @override
  TelemetryHistory build() {
    ref.listen<AsyncValue<SystemState>>(
      systemStateProvider,
      (_, next) {
        final sys = next.value;
        if (sys == null) return;
        final dev = ref.read(deviceConfigProvider).value;
        state = state.append(sys, deviceConfig: dev);
      },
    );

    final initialSys = ref.read(systemStateProvider).value;
    if (initialSys == null) return const TelemetryHistory();
    final initialDev = ref.read(deviceConfigProvider).value;
    return const TelemetryHistory().append(initialSys, deviceConfig: initialDev);
  }
}

final telemetryHistoryProvider =
    NotifierProvider<TelemetryHistoryNotifier, TelemetryHistory>(
      TelemetryHistoryNotifier.new,
    );
