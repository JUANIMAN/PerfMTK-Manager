import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/features/system/data/models/system_state.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/battery/presentation/widgets/battery_health_card.dart';
import 'package:manager/features/battery/presentation/widgets/live_battery_hero_card.dart';
import 'package:manager/features/battery/presentation/widgets/charge_bypass_card.dart';
import 'package:manager/features/battery/presentation/widgets/charge_speed_card.dart';
import 'package:manager/features/battery/presentation/widgets/thermal_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithLocalization(Widget child, {Locale locale = const Locale('es')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  setUpAll(() {
    WidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('ChargeBypassCard Adaptive Naming and Texts', () {
    testWidgets('displays Hardware Bypass title and active badge when hasHardwareBypass is true', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeBypassCard(
            isEnabled: true,
            hasHardwareBypass: true,
            batteryTempC: 34,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(tester.element(find.byType(ChargeBypassCard)).l10n.hwChargeBypassTitle), findsOneWidget);
      expect(find.text(tester.element(find.byType(ChargeBypassCard)).l10n.hwBypassActive), findsOneWidget);
      expect(find.text(tester.element(find.byType(ChargeBypassCard)).l10n.hwChargeBypassDesc), findsOneWidget);
    });

    testWidgets('displays Smart Fast Charge title and active badge when hasHardwareBypass is false', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeBypassCard(
            isEnabled: true,
            hasHardwareBypass: false,
            batteryTempC: 34,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeBypassCard)).l10n;
      expect(find.text(l10n.smartFastChargeTitle), findsOneWidget);
      expect(find.text(l10n.smartFastChargeActive), findsOneWidget);
      expect(find.text(l10n.smartFastChargeDesc), findsOneWidget);
      expect(find.text('${l10n.safetyGuardLimit}: 48°C'), findsOneWidget);
    });

    testWidgets('displays custom safetyLimitC when provided', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeBypassCard(
            isEnabled: false,
            hasHardwareBypass: false,
            batteryTempC: 34,
            safetyLimitC: 45,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeBypassCard)).l10n;
      expect(find.text('${l10n.safetyGuardLimit}: 45°C'), findsOneWidget);
    });
  });

  group('Battery Hero Discharging vs Bypass Logic', () {
    testWidgets('shows Descargando and remaining time estimate when unplugged, even if chargeBypass flag is true', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Discharging',
        chargeBypass: true,
        batteryCapacityPct: 89,
        chargeCurrentNowMa: 472,
        chargeVoltageNowMv: 4057,
        chargePowerW: 1.91,
        batteryTempC: 32,
        chargeFullMah: 5000,
        chargeCounterMah: 4450,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state, hasHardwareBypass: false),
        ),
      );
      await tester.pumpAndSettle();

      // Must display 'Descargando'
      expect(find.text('Descargando'), findsOneWidget);
      // Must NOT display 'Bypass Activo'
      expect(find.text('Bypass Activo'), findsNothing);
      // Must show calculated remaining time (~9 h 25 m de autonomía restante)
      expect(find.textContaining('de autonomía restante'), findsOneWidget);
      // Must NOT show direct AC feed banner
      expect(find.textContaining('Alimentación directa'), findsNothing);
    });

    testWidgets('shows Bypass Activo and direct power banner when charging with hardware bypass', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.performance,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: true,
        batteryCapacityPct: 70,
        chargeCurrentNowMa: 200,
        chargeVoltageNowMv: 4200,
        chargePowerW: 5.0,
        batteryTempC: 35,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state, hasHardwareBypass: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bypass Activo'), findsOneWidget);
      expect(find.textContaining('Alimentación directa por cable'), findsOneWidget);
    });

    testWidgets('shows Carga Rápida and thermal override banner when charging with smart fast charge (no HW bypass)', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.performance,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: true,
        batteryCapacityPct: 70,
        chargeCurrentNowMa: 3500,
        chargeVoltageNowMv: 4300,
        chargePowerW: 30.0,
        batteryTempC: 38,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state, hasHardwareBypass: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Carga Rápida'), findsOneWidget);
      expect(find.textContaining('Carga rápida en juegos activa'), findsOneWidget);
    });
  });

  group('English Localization Rendering', () {
    testWidgets('LiveBatteryHeroCard, BatteryHealthCard and ThermalSwitch render English strings', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Discharging',
        chargeBypass: false,
        batteryCapacityPct: 89,
        chargeCurrentNowMa: 472,
        chargeVoltageNowMv: 4057,
        chargePowerW: 1.91,
        batteryTempC: 32,
        chargeFullMah: 4900,
        chargeDesignMah: 5000,
        chargeCounterMah: 4450,
        batteryCycleCount: 120,
        batterySohPct: 97,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          Column(
            children: [
              const LiveBatteryHeroCard(state: state),
              const BatteryHealthCard(state: state),
              ThermalSwitch(isEnabled: true, onChanged: (_) {}),
            ],
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Discharging'), findsOneWidget);
      expect(find.textContaining('remaining'), findsOneWidget);
      expect(find.text('Drain: 472 mA'), findsOneWidget);
      expect(find.text('Excellent condition (97%)'), findsOneWidget);
      expect(find.text('Design'), findsOneWidget);
      expect(find.text('Thermal Protection Active (OEM)'), findsOneWidget);

      expect(find.text('Descargando'), findsNothing);
      expect(find.text('Diseño'), findsNothing);
      expect(find.textContaining('Excelente estado'), findsNothing);
      expect(find.textContaining('Protección Térmica Activa'), findsNothing);
    });
  });

  group('ChargeSpeedCard Live Current Sign Handling', () {
    testWidgets('shows absolute live current when charging with negative kernel current_now', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeSpeedCard(
            currentLimitMa: 0,
            liveCurrentMa: -6500,
            isCharging: true,
            onLimitChanged: (_) {},
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeSpeedCard)).l10n;
      expect(find.text(l10n.liveCurrentLabel(6500)), findsOneWidget);
    });

    testWidgets('hides live charging chip while discharging even with positive current_now', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeSpeedCard(
            currentLimitMa: 0,
            liveCurrentMa: 1500,
            isCharging: false,
            onLimitChanged: (_) {},
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeSpeedCard)).l10n;
      expect(find.text(l10n.liveCurrentLabel(1500)), findsNothing);
    });
  });

  group('LiveBatteryHeroCard Net Discharge While Plugged In', () {
    testWidgets('shows Consumo / CONSUMO and negative watts in ES when status is Charging but current_now is positive', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.performance,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: false,
        batteryCapacityPct: 80,
        chargeCurrentNowMa: 650,
        chargeVoltageNowMv: 4000,
        chargePowerW: 2.6,
        batteryTempC: 36,
        chargeFullMah: 5000,
        chargeCounterMah: 4000,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state),
          locale: const Locale('es'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Consumo'), findsOneWidget);
      expect(find.text('CONSUMO'), findsOneWidget);
      expect(find.text('-2.60 W'), findsOneWidget);
      expect(find.text('Consumo: 650 mA'), findsOneWidget);
      expect(find.text('Cargando'), findsNothing);
      expect(find.text('CARGA'), findsNothing);
    });

    testWidgets('shows Drain / DRAIN and negative watts in EN when status is Charging but current_now is positive', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.performance,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: false,
        batteryCapacityPct: 80,
        chargeCurrentNowMa: 650,
        chargeVoltageNowMv: 4000,
        chargePowerW: 2.6,
        batteryTempC: 36,
        chargeFullMah: 5000,
        chargeCounterMah: 4000,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Drain'), findsOneWidget);
      expect(find.text('DRAIN'), findsOneWidget);
      expect(find.text('-2.60 W'), findsOneWidget);
      expect(find.text('Drain: 650 mA'), findsOneWidget);
      expect(find.text('Charging'), findsNothing);
      expect(find.text('CHARGE'), findsNothing);
    });

    testWidgets('shows Charging / CHARGE and positive watts in EN when status is Charging with negative kernel current_now', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: false,
        batteryCapacityPct: 60,
        chargeCurrentNowMa: -3500,
        chargeVoltageNowMv: 4280,
        chargePowerW: 15.0,
        batteryTempC: 34,
        chargeFullMah: 5000,
        chargeCounterMah: 3000,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Charging'), findsOneWidget);
      expect(find.text('CHARGE'), findsOneWidget);
      expect(find.text('+15.00 W'), findsOneWidget);
      expect(find.textContaining('until full'), findsOneWidget);
      expect(find.text('Drain'), findsNothing);
      expect(find.text('DRAIN'), findsNothing);
    });

    testWidgets('shows Cargando / CARGA and positive watts in ES when status is Charging with negative kernel current_now', (tester) async {
      const state = SystemState(
        currentProfile: ProfileType.balanced,
        thermalState: ThermalState.enabled,
        chargeStatus: 'Charging',
        chargeBypass: false,
        batteryCapacityPct: 60,
        chargeCurrentNowMa: -3500,
        chargeVoltageNowMv: 4280,
        chargePowerW: 15.0,
        batteryTempC: 34,
        chargeFullMah: 5000,
        chargeCounterMah: 3000,
      );

      await tester.pumpWidget(
        _wrapWithLocalization(
          const LiveBatteryHeroCard(state: state),
          locale: const Locale('es'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cargando'), findsOneWidget);
      expect(find.text('CARGA'), findsOneWidget);
      expect(find.text('+15.00 W'), findsOneWidget);
      expect(find.textContaining('para carga completa'), findsOneWidget);
      expect(find.text('Consumo'), findsNothing);
      expect(find.text('CONSUMO'), findsNothing);
    });
  });
}
