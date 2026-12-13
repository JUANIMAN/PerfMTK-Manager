import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/shm_telemetry_decoder.dart';

void main() {
  group('SystemState parsing', () {
    test('parses battery_care and telemetry correctly from JSON', () {
      final json = {
        'version': '16.1',
        'active_profile': 'performance',
        'current_app': 'com.tencent.ig',
        'screen_on': true,
        'fg_engine': 'LSPosed Hook (Push)',
        'soc': {
          'name': 'mt6897',
          'arch': '4+3+1',
          'gpu_type': 'gpufreqv2',
        },
        'cpu_clusters': 'P0: 2200MHz | P1: 3000MHz | P2: 3350MHz',
        'gpu_freq': '1400MHz',
        'dram_freq': '2133MHz',
        'display_fps': 120,
        'game_fps': 59,
        'charge': {
          'bypass': true,
          'mode': 'gentle',
          'gentle_charge_ma': 500,
          'battery_temp_c': 35,
          'battery_capacity': 85,
        },
        'battery_care': {
          'enabled': true,
          'limit_pct': 80,
          'suspended': true,
        },
        'temperatures': {
          'soc_c': 42.5,
          'battery_c': 35,
        },
        'uclamp': 'min: 1024 | max: max',
        'drivers_active': 8,
      };

      final state = SystemState.fromJson(json);

      expect(state.version, '16.1');
      expect(state.currentProfile, ProfileType.performance);
      expect(state.currentApp, 'com.tencent.ig');
      expect(state.displayFps, 120);
      expect(state.gameFps, 59);
      expect(state.chargeBypass, true);
      expect(state.chargeMode, 'gentle');
      expect(state.gentleChargeMa, 500);
      expect(state.batteryTempC, 35);
      expect(state.socTempC, 42.5);
      expect(state.batteryCapacityPct, 85);
      expect(state.batteryCareEnabled, true);
      expect(state.batteryCareLimitPct, 80);
      expect(state.batteryCareSuspended, true);
      expect(state.driversActive, 8);
    });

    test('handles missing battery_care block gracefully with defaults', () {
      final json = {
        'version': '16.1',
        'active_profile': 'balanced',
      };

      final state = SystemState.fromJson(json);

      expect(state.currentProfile, ProfileType.balanced);
      expect(state.batteryCareEnabled, false);
      expect(state.batteryCareLimitPct, 80);
      expect(state.batteryCareSuspended, false);
    });

    test('parses thermal_state directly from JSON if present', () {
      final jsonDisabled = {
        'version': '16.1',
        'active_profile': 'performance',
        'thermal_state': 'disabled',
      };
      final stateDisabled = SystemState.fromJson(jsonDisabled);
      expect(stateDisabled.thermalState, ThermalState.disabled);

      final jsonEnabled = {
        'version': '16.1',
        'active_profile': 'powersave',
        'thermal_state': 'enabled',
      };
      final stateEnabled = SystemState.fromJson(jsonEnabled);
      expect(stateEnabled.thermalState, ThermalState.enabled);
    });

    test('parses powerhook and cpu_dma_latency_us from JSON', () {
      final json = {
        'version': '17.3',
        'active_profile': 'performance',
        'cpu_dma_latency_us': 100,
        'powerhook': {
          'wrapped': true,
          'active': true,
          'abi_version': 4,
          'hal_pid': 1203,
        },
      };

      final state = SystemState.fromJson(json);

      expect(state.powerhookWrapped, isTrue);
      expect(state.powerhookActive, isTrue);
      expect(state.powerhookAbiVersion, 4);
      expect(state.powerhookHalPid, 1203);
      expect(state.cpuDmaLatencyUs, 100);
    });

    test('handles missing powerhook block gracefully with defaults', () {
      final json = {
        'version': '17.3',
        'active_profile': 'balanced',
      };

      final state = SystemState.fromJson(json);

      expect(state.powerhookWrapped, isFalse);
      expect(state.powerhookActive, isFalse);
      expect(state.powerhookAbiVersion, isNull);
      expect(state.powerhookHalPid, isNull);
      expect(state.cpuDmaLatencyUs, isNull);
    });

    test('decodes PowerHook flags from SHM shared memory snapshot', () {
      final bytes = Uint8List(ShmLayout.structSize);
      final bd = ByteData.sublistView(bytes);
      bd.setUint32(ShmLayout.magicOffset, ShmLayout.magic, Endian.host);
      bd.setUint32(ShmLayout.versionOffset, ShmLayout.version, Endian.host);
      bd.setUint32(
        ShmLayout.flagsOffset,
        ShmLayout.flagScreenOn |
            ShmLayout.flagPowerhookWrapped |
            ShmLayout.flagPowerhookActive,
        Endian.host,
      );

      final decoded = ShmTelemetryDecoder.decode(bytes, bd);
      expect(decoded, isNotNull);
      expect(decoded!.screenOn, isTrue);
      expect(decoded.powerhookWrapped, isTrue);
      expect(decoded.powerhookActive, isTrue);
    });
  });
}
