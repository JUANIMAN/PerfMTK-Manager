import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/perf_config/presentation/widgets/gpu_card.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('GpuCard GED_KPI_ENABLE selector', () {
    testWidgets('hides selector when hasGedKpi is false', (tester) async {
      await tester.pumpWidget(
        _wrap(
          GpuCard(
            gpuFreq: -1,
            gpuGovernor: 'simple_ondemand',
            availableFreqs: const [1400000, 900000, 265000],
            availableGovernors: const ['simple_ondemand'],
            hasGedKpi: false,
            gedKpiEnable: -1,
            color: Colors.blue,
            onChanged: ({freq, governor, minFreq, maxFreq, gedKpiEnable}) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(GpuCard)).l10n;
      expect(find.text(l10n.gedKpiTitle), findsNothing);
      expect(find.text('GED_KPI_ENABLE'), findsNothing);
    });

    testWidgets(
      'shows tri-state Auto | Off | On selector and emits callbacks when hasGedKpi is true',
      (tester) async {
        int? lastGedKpi;
        var currentGedKpi = -1;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return _wrap(
                GpuCard(
                  gpuFreq: -1,
                  gpuGovernor: 'simple_ondemand',
                  availableFreqs: const [1400000, 900000, 265000],
                  availableGovernors: const ['simple_ondemand'],
                  hasGedKpi: true,
                  gedKpiEnable: currentGedKpi,
                  color: Colors.blue,
                  onChanged: ({freq, governor, minFreq, maxFreq, gedKpiEnable}) {
                    lastGedKpi = gedKpiEnable;
                    setState(() => currentGedKpi = gedKpiEnable ?? currentGedKpi);
                  },
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        final l10n = tester.element(find.byType(GpuCard)).l10n;
        expect(find.text(l10n.gedKpiTitle), findsOneWidget);
        expect(find.text('GED_KPI_ENABLE'), findsOneWidget);
        expect(find.text(l10n.fpsgoAutoOption), findsOneWidget);
        expect(find.text(l10n.offOption), findsOneWidget);
        expect(find.text(l10n.onOption), findsOneWidget);

        await tester.tap(find.text(l10n.offOption));
        await tester.pumpAndSettle();
        expect(lastGedKpi, equals(0));

        await tester.tap(find.text(l10n.onOption));
        await tester.pumpAndSettle();
        expect(lastGedKpi, equals(1));

        await tester.tap(find.text(l10n.fpsgoAutoOption));
        await tester.pumpAndSettle();
        expect(lastGedKpi, equals(-1));
      },
    );
  });
}
