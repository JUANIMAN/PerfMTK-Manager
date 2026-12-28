import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/core/ui/action_runner.dart';
import 'package:manager/features/battery/presentation/widgets/battery_care_card.dart';
import 'package:manager/features/battery/presentation/widgets/battery_health_card.dart';
import 'package:manager/features/battery/presentation/widgets/charge_bypass_card.dart';
import 'package:manager/features/battery/presentation/widgets/charge_speed_card.dart';
import 'package:manager/features/battery/presentation/widgets/live_battery_hero_card.dart';
import 'package:manager/features/battery/presentation/widgets/thermal_switch.dart';
import 'package:manager/features/perf_config/presentation/perf_config_provider.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/features/system/presentation/system_provider.dart';
import 'package:manager/features/system/presentation/telemetry_history_provider.dart';
import 'package:manager/l10n/l10n.dart';

class BatteryScreen extends ConsumerWidget {
  const BatteryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasData = ref.watch(systemStateProvider.select((a) => a.hasValue));
    final isLoading = ref.watch(systemStateProvider.select((a) => a.isLoading));

    if (!hasData) {
      if (isLoading) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      final error = ref.watch(systemStateProvider.select((a) => a.error));
      return Scaffold(body: _BatteryErrorView(error: error ?? 'Unknown error'));
    }

    return const Scaffold(body: _BatteryContent());
  }
}

class _BatteryContent extends ConsumerWidget {
  const _BatteryContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pc = context.perfColors;
    final hasChargeBypass = ref.watch(
      deviceConfigProvider.select((a) => a.value?.hasChargeBypass ?? true),
    );
    final hasBatteryCare = ref.watch(
      deviceConfigProvider.select((a) => a.value?.hasBatteryCare ?? true),
    );

    final controlCards = <Widget>[
      const _ChargeSpeedSection(),
      if (hasBatteryCare) const _BatteryCareSection(),
      if (hasChargeBypass) const _ChargeBypassSection(),
      const _ThermalSwitchSection(),
    ];

    return RefreshIndicator(
      onRefresh: () => ref.read(systemStateProvider.notifier).refresh(),
      child: CustomScrollView(
        key: const PageStorageKey('battery_scroll_view'),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacing16,
              AppConstants.spacing10,
              AppConstants.spacing16,
              AppConstants.spacing80 + AppConstants.spacing24,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _BatteryHeroSection(),
                  const SizedBox(height: AppConstants.spacing14),
                  MachinedPanel(
                    radius: 20,
                    child: Column(
                      children: [
                        for (var i = 0; i < controlCards.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: pc.border),
                          controlCards[i],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacing14),
                  const _BatteryHealthSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatteryHeroSection extends ConsumerWidget {
  const _BatteryHeroSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroSlice = ref.watch(
      systemStateProvider.select((async) {
        final s = async.value;
        if (s == null) return null;
        return (
          capacity: s.batteryCapacityPct,
          status: s.chargeStatus,
          bypass: s.chargeBypass,
          careEnabled: s.batteryCareEnabled,
          careLimit: s.batteryCareLimitPct,
          careSuspended: s.batteryCareSuspended,
          currentMa: s.chargeCurrentNowMa,
          voltageMv: s.chargeVoltageNowMv,
          powerW: s.chargePowerW,
          tempC: s.batteryTempC,
          fullMah: s.chargeFullMah,
          designMah: s.chargeDesignMah,
          counterMah: s.chargeCounterMah,
        );
      }),
    );
    if (heroSlice == null) return const SizedBox.shrink();

    final powerHistory = ref.watch(
      telemetryHistoryProvider.select((h) => h.powerWatts),
    );
    final hasHardwareBypass = ref.watch(
      deviceConfigProvider.select((a) => a.value?.hasHardwareBypass ?? false),
    );

    return LiveBatteryHeroCard(
      state: SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        batteryCapacityPct: heroSlice.capacity,
        chargeStatus: heroSlice.status,
        chargeBypass: heroSlice.bypass,
        batteryCareEnabled: heroSlice.careEnabled,
        batteryCareLimitPct: heroSlice.careLimit,
        batteryCareSuspended: heroSlice.careSuspended,
        chargeCurrentNowMa: heroSlice.currentMa,
        chargeVoltageNowMv: heroSlice.voltageMv,
        chargePowerW: heroSlice.powerW,
        batteryTempC: heroSlice.tempC,
        chargeFullMah: heroSlice.fullMah,
        chargeDesignMah: heroSlice.designMah,
        chargeCounterMah: heroSlice.counterMah,
      ),
      hasHardwareBypass: hasHardwareBypass,
      powerHistory: powerHistory,
    );
  }
}

class _ChargeSpeedSection extends ConsumerWidget {
  const _ChargeSpeedSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slice = ref.watch(
      systemStateProvider.select((async) {
        final s = async.value;
        if (s == null) return null;
        return (
          limitMa: s.chargeCurrentLimitMa ?? 0,
          liveMa: s.chargeCurrentNowMa,
          isCharging: s.chargeStatus.toLowerCase() == 'charging',
        );
      }),
    );
    if (slice == null) return const SizedBox.shrink();

    final isChanging = ref.watch(isChangingChargeCurrentLimitProvider);
    return ChargeSpeedCard(
      embedded: true,
      currentLimitMa: slice.limitMa,
      liveCurrentMa: slice.liveMa,
      isCharging: slice.isCharging,
      isChanging: isChanging,
      onLimitChanged: (ma) {
        unawaited(
          runUiAction(
            context,
            () => ref
                .read(systemStateProvider.notifier)
                .setChargeCurrentLimit(ma),
          ),
        );
      },
    );
  }
}

class _BatteryCareSection extends ConsumerWidget {
  const _BatteryCareSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slice = ref.watch(
      systemStateProvider.select((async) {
        final s = async.value;
        if (s == null) return null;
        return (
          enabled: s.batteryCareEnabled,
          limitPct: s.batteryCareLimitPct,
          suspended: s.batteryCareSuspended,
          capacityPct: s.batteryCapacityPct,
        );
      }),
    );
    if (slice == null) return const SizedBox.shrink();

    final isChanging = ref.watch(isChangingBatteryCareProvider);
    return BatteryCareCard(
      key: const ValueKey('battery_screen_care_card'),
      embedded: true,
      isEnabled: slice.enabled,
      limitPct: slice.limitPct,
      isSuspended: slice.suspended,
      currentCapacity: slice.capacityPct,
      isChanging: isChanging,
      onToggle: (enabled) {
        unawaited(
          runUiAction(
            context,
            () => ref
                .read(systemStateProvider.notifier)
                .setBatteryCare(enabled, slice.limitPct),
          ),
        );
      },
      onLimitChanged: (limit) {
        unawaited(
          runUiAction(
            context,
            () => ref
                .read(systemStateProvider.notifier)
                .setBatteryCare(slice.enabled, limit),
          ),
        );
      },
    );
  }
}

class _ChargeBypassSection extends ConsumerWidget {
  const _ChargeBypassSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slice = ref.watch(
      systemStateProvider.select((async) {
        final s = async.value;
        if (s == null) return null;
        return (
          bypass: s.chargeBypass,
          tempC: s.batteryTempC,
          profile: s.currentProfile,
        );
      }),
    );
    if (slice == null) return const SizedBox.shrink();

    final hasHardwareBypass = ref.watch(
      deviceConfigProvider.select((a) => a.value?.hasHardwareBypass ?? false),
    );
    final hasChargeSuspend = ref.watch(
      deviceConfigProvider.select((a) => a.value?.hasChargeSuspend ?? false),
    );
    final safetyLimitC = ref.watch(
      profileConfigProvider(slice.profile).select(
        (a) => a.value?.chargeThermal.batteryTempLimit ?? 48,
      ),
    );
    final isChanging = ref.watch(isChangingChargeBypassProvider);

    return ChargeBypassCard(
      key: const ValueKey('battery_screen_bypass_card'),
      embedded: true,
      isEnabled: slice.bypass,
      hasHardwareBypass: hasHardwareBypass,
      hasChargeSuspend: hasChargeSuspend,
      batteryTempC: slice.tempC,
      safetyLimitC: safetyLimitC,
      isChanging: isChanging,
      onChanged: (enabled) {
        unawaited(
          runUiAction(
            context,
            () => ref
                .read(systemStateProvider.notifier)
                .setChargeBypass(enabled),
          ),
        );
      },
    );
  }
}

class _ThermalSwitchSection extends ConsumerWidget {
  const _ThermalSwitchSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thermalEnabled = ref.watch(
      systemStateProvider.select(
        (a) => a.value?.thermalState == ThermalState.enabled,
      ),
    );
    final isChanging = ref.watch(isChangingThermalProvider);

    return ThermalSwitch(
      key: const ValueKey('battery_screen_thermal_switch'),
      embedded: true,
      isEnabled: thermalEnabled,
      isChanging: isChanging,
      onChanged: (enabled) {
        final target = enabled ? ThermalState.enabled : ThermalState.disabled;
        unawaited(
          runUiAction(
            context,
            () => ref
                .read(systemStateProvider.notifier)
                .setThermalState(target),
          ),
        );
      },
    );
  }
}

class _BatteryHealthSection extends ConsumerWidget {
  const _BatteryHealthSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slice = ref.watch(
      systemStateProvider.select((async) {
        final s = async.value;
        if (s == null) return null;
        return (
          cycles: s.batteryCycleCount,
          soh: s.batterySohPct,
          fullMah: s.chargeFullMah,
          designMah: s.chargeDesignMah,
          counterMah: s.chargeCounterMah,
          capacityPct: s.batteryCapacityPct,
        );
      }),
    );
    if (slice == null) return const SizedBox.shrink();

    return BatteryHealthCard(
      key: const ValueKey('battery_screen_health_card'),
      state: SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        batteryCycleCount: slice.cycles,
        batterySohPct: slice.soh,
        chargeFullMah: slice.fullMah,
        chargeDesignMah: slice.designMah,
        chargeCounterMah: slice.counterMah,
        batteryCapacityPct: slice.capacityPct,
      ),
    );
  }
}

class _BatteryErrorView extends ConsumerWidget {
  final Object error;
  const _BatteryErrorView({required this.error});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppConstants.spacing16),
            Text(
              context.l10n.errorLoadingBattery('$error'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppConstants.spacing16),
            FilledButton.tonal(
              onPressed: () => ref.read(systemStateProvider.notifier).refresh(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
