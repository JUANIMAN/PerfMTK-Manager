import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:manager/features/perf_config/presentation/widgets/charge_thermal_card.dart';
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

  group('ChargeThermalCard Adaptive Naming and Sliders', () {
    testWidgets('displays Hardware Bypass, Turbo Charge, and min battery slider when hasHardwareBypass is true', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeThermalCard(
            bypassChargeThrottle: false,
            hardwareChargeBypass: true,
            unlockFpsThermal: false,
            batteryTempLimit: 48,
            color: Colors.blue,
            hasChargeBypass: true,
            hasHardwareBypass: true,
            hasSmartFastCharge: true,
            onChanged: ({
              required bool bypassChargeThrottle,
              required bool hardwareChargeBypass,
              required bool unlockFpsThermal,
              required int batteryTempLimit,
              required bool disableThermalServices,
              required int gentleChargeMa,
              required int bypassMinBattPct,
            }) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeThermalCard)).l10n;
      expect(find.text(l10n.hwChargeBypassTitle), findsOneWidget);
      expect(find.text(l10n.smartFastChargeTitle), findsOneWidget);
      expect(find.text(l10n.chargeMutualExclusionHint), findsOneWidget);
      expect(find.text(l10n.bypassMinBatt), findsOneWidget);
    });

    testWidgets('displays Smart Fast Charge title and HIDES HW bypass and min battery slider when hasHardwareBypass is false', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeThermalCard(
            bypassChargeThrottle: true,
            hardwareChargeBypass: false,
            unlockFpsThermal: false,
            batteryTempLimit: 48,
            color: Colors.blue,
            hasChargeBypass: true,
            hasHardwareBypass: false,
            onChanged: ({
              required bool bypassChargeThrottle,
              required bool hardwareChargeBypass,
              required bool unlockFpsThermal,
              required int batteryTempLimit,
              required bool disableThermalServices,
              required int gentleChargeMa,
              required int bypassMinBattPct,
            }) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeThermalCard)).l10n;
      expect(find.text(l10n.smartFastChargeTitle), findsOneWidget);
      expect(find.text(l10n.hwChargeBypassTitle), findsNothing);
      expect(find.text(l10n.chargeMutualExclusionHint), findsNothing);
      expect(find.text(l10n.bypassMinBatt), findsNothing);
    });

    testWidgets('enforces mutual exclusion: enabling Turbo Charge disables Hardware Charge Bypass', (tester) async {
      bool? emittedTurbo;
      bool? emittedHw;

      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeThermalCard(
            bypassChargeThrottle: false,
            hardwareChargeBypass: true,
            unlockFpsThermal: false,
            batteryTempLimit: 48,
            color: Colors.blue,
            hasChargeBypass: true,
            hasHardwareBypass: true,
            hasSmartFastCharge: true,
            onChanged: ({
              required bool bypassChargeThrottle,
              required bool hardwareChargeBypass,
              required bool unlockFpsThermal,
              required int batteryTempLimit,
              required bool disableThermalServices,
              required int gentleChargeMa,
              required int bypassMinBattPct,
            }) {
              emittedTurbo = bypassChargeThrottle;
              emittedHw = hardwareChargeBypass;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('turbo_charge_switch')));
      await tester.pumpAndSettle();

      expect(emittedTurbo, isTrue);
      expect(emittedHw, isFalse);
    });

    testWidgets('enforces mutual exclusion: enabling Hardware Charge Bypass disables Turbo Charge', (tester) async {
      bool? emittedTurbo;
      bool? emittedHw;

      await tester.pumpWidget(
        _wrapWithLocalization(
          ChargeThermalCard(
            bypassChargeThrottle: true,
            hardwareChargeBypass: false,
            unlockFpsThermal: false,
            batteryTempLimit: 48,
            color: Colors.blue,
            hasChargeBypass: true,
            hasHardwareBypass: true,
            hasSmartFastCharge: true,
            onChanged: ({
              required bool bypassChargeThrottle,
              required bool hardwareChargeBypass,
              required bool unlockFpsThermal,
              required int batteryTempLimit,
              required bool disableThermalServices,
              required int gentleChargeMa,
              required int bypassMinBattPct,
            }) {
              emittedTurbo = bypassChargeThrottle;
              emittedHw = hardwareChargeBypass;
            },
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ChargeThermalCard)).l10n;
      expect(find.text(l10n.chargeMutualExclusionHint), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hw_charge_bypass_switch')));
      await tester.pumpAndSettle();

      expect(emittedHw, isTrue);
      expect(emittedTurbo, isFalse);
    });
  });
}
