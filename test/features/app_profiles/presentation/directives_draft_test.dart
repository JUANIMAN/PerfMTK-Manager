import 'package:flutter_test/flutter_test.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/directives_draft.dart';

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
}
