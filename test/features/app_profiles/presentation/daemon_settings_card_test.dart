import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/app_profiles/presentation/app_profile_provider.dart';
import 'package:manager/features/app_profiles/presentation/widgets/daemon_settings_card.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

const _sampleState = AppProfileState(
  appProfiles: [],
  defaultProfile: ProfileType.balanced,
  screenOffProfile: ProfileType.powersave,
  appDebounceMs: 3000,
  configExists: true,
);

Widget _wrap(Widget child, {Locale locale = const Locale('es')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('DaemonSettingsCard reset downscale button', () {
    testWidgets('hides reset downscale section when hasGameDownscale is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DaemonSettingsCard(
            state: _sampleState,
            hasGameDownscale: false,
            onSelectScreenOffProfile: (_) {},
            onCommitDebounce: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(DaemonSettingsCard)).l10n;
      expect(find.text(l10n.resetDownscaleButton), findsNothing);
    });

    testWidgets(
      'shows loading indicator while running and success snackbar on completion',
      (tester) async {
        final completer = Completer<bool>();
        var calls = 0;

        await tester.pumpWidget(
          _wrap(
            DaemonSettingsCard(
              state: _sampleState,
              hasGameDownscale: true,
              onSelectScreenOffProfile: (_) {},
              onCommitDebounce: (_) {},
              onResetDownscale: () {
                calls++;
                return completer.future;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = tester.element(find.byType(DaemonSettingsCard)).l10n;
        final button = find.text(l10n.resetDownscaleButton);
        expect(button, findsOneWidget);

        await tester.tap(button);
        await tester.pump();
        expect(calls, equals(1));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        completer.complete(true);
        await tester.pumpAndSettle();

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text(l10n.resetDownscaleSuccess), findsOneWidget);
      },
    );

    testWidgets('shows failure snackbar when callback returns false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DaemonSettingsCard(
            state: _sampleState,
            hasGameDownscale: true,
            onSelectScreenOffProfile: (_) {},
            onCommitDebounce: (_) {},
            onResetDownscale: () async => false,
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(DaemonSettingsCard)).l10n;
      await tester.tap(find.text(l10n.resetDownscaleButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.resetDownscaleFailed), findsOneWidget);
    });

    testWidgets(
      'keeps reset downscale button enabled when configExists is false',
      (tester) async {
        var calls = 0;
        const noConfigState = AppProfileState(
          appProfiles: [],
          defaultProfile: ProfileType.balanced,
          screenOffProfile: ProfileType.powersave,
          appDebounceMs: 3000,
          configExists: false,
        );

        await tester.pumpWidget(
          _wrap(
            DaemonSettingsCard(
              state: noConfigState,
              hasGameDownscale: true,
              onSelectScreenOffProfile: (_) {},
              onCommitDebounce: (_) {},
              onResetDownscale: () async {
                calls++;
                return true;
              },
            ),
            locale: const Locale('es'),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = tester.element(find.byType(DaemonSettingsCard)).l10n;
        await tester.tap(find.text(l10n.resetDownscaleButton));
        await tester.pumpAndSettle();

        expect(calls, equals(1));
        expect(find.text(l10n.resetDownscaleSuccess), findsOneWidget);
      },
    );
  });
}
