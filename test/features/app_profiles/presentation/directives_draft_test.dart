import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/directives_draft.dart';
import 'package:manager/features/system/data/models/profile.dart';

void main() {
  test('round-trips editable directives and preserves hidden ones', () {
    const source = AppDirectives(
      gbe: 1,
      chargeBypass: true,
      gentleCharge: 500,
      fps: 120,
      dramMin: 800,
      uclampMax: 40,
    );

    final draft = DirectivesDraft.from(source);
    final back = draft.toDirectives(base: source);

    expect(draft.activeCount, 4);
    expect(back.gbe, 1);
    expect(back.chargeBypass, isTrue);
    expect(back.gentleCharge, 500);
    expect(back.fps, 120);
    expect(back.dramMin, 800);
    expect(back.uclampMax, 40);
  });

  test('clear resets every editable directive', () {
    final draft = DirectivesDraft.from(
      const AppDirectives(gbe: 1, renderBoost: 1, fps: 90),
    )..clear();

    expect(draft.activeCount, 0);
    expect(draft.toDirectives().isEmpty, isTrue);
  });

  test('null source yields an empty draft', () {
    expect(DirectivesDraft.from(null).activeCount, 0);
  });

  test('round-trips gpu_min, gpu_max, and unknown extra directives', () {
    final source = AppDirectives.fromParts([
      'gbe=1',
      'gpu_min=450000',
      'gpu_max=1222000',
      'future_flag=42',
    ]);

    expect(source.gpuMin, 450000);
    expect(source.gpuMax, 1222000);
    expect(source.extraDirectives, ['future_flag=42']);

    final draft = DirectivesDraft.from(source);
    final back = draft.toDirectives(base: source);
    expect(back.gpuMin, 450000);
    expect(back.gpuMax, 1222000);
    expect(back.extraDirectives, ['future_flag=42']);

    final conf = back.toConfString();
    expect(conf, contains('gbe=1'));
    expect(conf, contains('gpu_min=450000'));
    expect(conf, contains('gpu_max=1222000'));
    expect(conf, contains('future_flag=42'));
  });

  test('round-trips trim_bg directive and compares drafts accurately', () {
    final parsedOn = AppDirectives.fromParts(['trim_bg=on']);
    final parsedOff = AppDirectives.fromParts(['trim_bg=off']);
    expect(parsedOn.trimBg, isTrue);
    expect(parsedOff.trimBg, isFalse);
    expect(parsedOff.toConfString(), ';trim_bg=off');

    final initial = DirectivesDraft.from(const AppDirectives(gbe: 1));
    final edited = DirectivesDraft.from(const AppDirectives(gbe: 1));
    expect(edited.differsFrom(initial), isFalse);

    edited.trimBg = true;
    expect(edited.activeCount, 2);
    expect(edited.differsFrom(initial), isTrue);

    final back = edited.toDirectives();
    expect(back.trimBg, isTrue);
    expect(back.toConfString(), contains('trim_bg=on'));

    edited.clear();
    expect(edited.trimBg, isFalse);
    expect(edited.activeCount, 0);
  });

  test('round-trips explicit render_boost=0 and counts it as active', () {
    final source = AppDirectives.fromParts(['render_boost=0']);
    expect(source.renderBoost, 0);

    final draft = DirectivesDraft.from(source);
    expect(draft.renderBoost, 0);
    expect(draft.activeCount, 1);

    final back = draft.toDirectives(
      base: source,
      profile: ProfileType.performance,
    );
    expect(back.renderBoost, 0);
    expect(back.toConfString(), ';render_boost=0');
  });

  test('toggles renderBoost with profile_engine default parity', () {
    // Performance defaults ON -> toggle off emits 0, toggle on restores null.
    final perf = DirectivesDraft.from(null);
    expect(perf.isRenderBoostEnabledFor(ProfileType.performance), isTrue);
    perf.toggleRenderBoostFor(ProfileType.performance);
    expect(perf.renderBoost, 0);
    expect(perf.isRenderBoostEnabledFor(ProfileType.performance), isFalse);
    expect(
      perf.toDirectives(profile: ProfileType.performance).toConfString(),
      ';render_boost=0',
    );
    perf.toggleRenderBoostFor(ProfileType.performance);
    expect(perf.renderBoost, isNull);
    expect(perf.isRenderBoostEnabledFor(ProfileType.performance), isTrue);

    // Balanced + GBE=1 also defaults ON -> toggle off emits 0, toggle on -> null.
    final gbeBalanced = DirectivesDraft.from(const AppDirectives(gbe: 1));
    expect(gbeBalanced.isRenderBoostEnabledFor(ProfileType.balanced), isTrue);
    gbeBalanced.toggleRenderBoostFor(ProfileType.balanced);
    expect(gbeBalanced.renderBoost, 0);
    expect(gbeBalanced.isRenderBoostEnabledFor(ProfileType.balanced), isFalse);
    gbeBalanced.toggleRenderBoostFor(ProfileType.balanced);
    expect(gbeBalanced.renderBoost, isNull);

    // Balanced without GBE defaults OFF -> toggle on emits 1, toggle off -> null.
    final bal = DirectivesDraft.from(null);
    expect(bal.isRenderBoostEnabledFor(ProfileType.balanced), isFalse);
    bal.toggleRenderBoostFor(ProfileType.balanced);
    expect(bal.renderBoost, 1);
    expect(bal.isRenderBoostEnabledFor(ProfileType.balanced), isTrue);
    bal.toggleRenderBoostFor(ProfileType.balanced);
    expect(bal.renderBoost, isNull);
    expect(bal.isRenderBoostEnabledFor(ProfileType.balanced), isFalse);
  });

  test('strips redundant render_boost=0 when switching to non-perf profile', () {
    final draft = DirectivesDraft.from(const AppDirectives(renderBoost: 0));
    expect(
      draft.toDirectives(profile: ProfileType.performance).renderBoost,
      0,
    );
    expect(
      draft.toDirectives(profile: ProfileType.balanced).renderBoost,
      isNull,
    );
  });

  test('round-trips ged_kpi intact without exposing it in draft activeCount or clear', () {
    for (final v in [-1, 0, 1]) {
      final source = AppDirectives.fromParts(['ged_kpi=$v', 'fps=90']);
      expect(source.gedKpi, v);
      expect(source.toConfString(), contains('ged_kpi=$v'));

      final draft = DirectivesDraft.from(source);
      expect(draft.activeCount, 1); // only fps counts
      draft.clear();
      final back = draft.toDirectives(base: source);
      expect(back.gedKpi, v);
      expect(back.fps, isNull);
      expect(back.toConfString(), ';ged_kpi=$v');
    }
  });

  test('parses 1 or 2 decimals for downscale and serializes always 2 decimals', () {
    final cases = <String, ({int pct, String serialized})>{
      '0.3': (pct: 30, serialized: '0.30'),
      '0.30': (pct: 30, serialized: '0.30'),
      '0.5': (pct: 50, serialized: '0.50'),
      '0.6': (pct: 60, serialized: '0.60'),
      '0.65': (pct: 65, serialized: '0.65'),
      '0.7': (pct: 70, serialized: '0.70'),
      '0.70': (pct: 70, serialized: '0.70'),
      '0.75': (pct: 75, serialized: '0.75'),
      '0.85': (pct: 85, serialized: '0.85'),
      '0.9': (pct: 90, serialized: '0.90'),
      '0.90': (pct: 90, serialized: '0.90'),
    };
    for (final entry in cases.entries) {
      final parsed = AppDirectives.fromParts(['downscale=${entry.key}']);
      expect(parsed.downscalePct, entry.value.pct, reason: entry.key);
      expect(parsed.toConfString(), ';downscale=${entry.value.serialized}');
    }

    for (final invalid in ['0.25', '0.95', '0.72', '1.0', '1.00', '0.700', 'abc', '']) {
      final parsed = AppDirectives.fromParts(['downscale=$invalid']);
      expect(parsed.downscalePct, isNull, reason: invalid);
    }

    final initial = DirectivesDraft.from(const AppDirectives(downscalePct: 75));
    expect(initial.activeCount, 1);
    final edited = DirectivesDraft.from(const AppDirectives(downscalePct: 75));
    expect(edited.differsFrom(initial), isFalse);
    edited.downscalePct = 60;
    expect(edited.differsFrom(initial), isTrue);
    expect(edited.toDirectives().toConfString(), ';downscale=0.60');
    edited.clear();
    expect(edited.downscalePct, isNull);
    expect(edited.activeCount, 0);
  });
}
