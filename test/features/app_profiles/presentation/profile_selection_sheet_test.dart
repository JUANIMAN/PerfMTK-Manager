import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/profile_selection_sheet.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

AppInfo _makeApp() => AppInfo.create({
  'name': 'Sample Game',
  'package_name': 'com.example.game',
  'is_system_app': false,
});

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('ProfileSelectionSheet downscale rail & ged_kpi absence', () {
    testWidgets('hides downscale rail when hasGameDownscale is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ProfileSelectionSheet(
            app: _makeApp(),
            currentProfile: ProfileType.performance,
            hasGameDownscale: false,
            onProfileSelected: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = tester.element(find.byType(ProfileSelectionSheet)).l10n;
      expect(find.text(l10n.downscaleTitle.toUpperCase()), findsNothing);
      expect(find.text(l10n.downscaleHint), findsNothing);
      expect(find.text('100%'), findsNothing);
      expect(find.text(l10n.gedKpiTitle), findsNothing);
    });

    testWidgets(
      'shows preset rail options, custom pill when loaded with 65%, preserves ged_kpi, and has no ged_kpi UI',
      (tester) async {
        ProfileType? savedProfile;
        AppDirectives? savedDirectives;

        await tester.pumpWidget(
          _wrap(
            ProfileSelectionSheet(
              app: _makeApp(),
              currentProfile: ProfileType.performance,
              currentDirectives: const AppDirectives(
                downscalePct: 65,
                gedKpi: 1,
              ),
              hasGameDownscale: true,
              onProfileSelected: (profile, directives) {
                savedProfile = profile;
                savedDirectives = directives;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = tester.element(find.byType(ProfileSelectionSheet)).l10n;
        expect(find.text(l10n.downscaleTitle.toUpperCase()), findsOneWidget);
        expect(find.text(l10n.downscaleHint), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('85%'), findsOneWidget);
        expect(find.text('75%'), findsOneWidget);
        expect(find.text('70%'), findsOneWidget);
        expect(find.text('60%'), findsOneWidget);
        expect(find.text('50%'), findsOneWidget);
        expect(find.text('65%'), findsOneWidget); // custom pill

        // Ensure NO ged_kpi UI exists in ProfileSelectionSheet
        expect(find.textContaining('GED', findRichText: true), findsNothing);
        expect(find.text(l10n.gedKpiTitle), findsNothing);

        await tester.tap(find.text('70%'));
        await tester.pumpAndSettle();
        // Custom 65% pill remains visible during the edit session
        expect(find.text('65%'), findsOneWidget);

        await tester.tap(find.text(l10n.appSheetApply));
        await tester.pumpAndSettle();

        expect(savedProfile, ProfileType.performance);
        expect(savedDirectives?.downscalePct, 70);
        expect(savedDirectives?.gedKpi, 1);
      },
    );

    testWidgets('omits custom pill when loaded with a standard preset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          ProfileSelectionSheet(
            app: _makeApp(),
            currentProfile: ProfileType.balanced,
            currentDirectives: const AppDirectives(downscalePct: 75),
            hasGameDownscale: true,
            onProfileSelected: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('100%'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('65%'), findsNothing);
    });
  });
}
