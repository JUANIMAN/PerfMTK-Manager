import 'package:manager/features/app_profiles/data/app_profile.dart';

/// Editable copy of an app's [AppDirectives] used by the profile sheet.
///
/// Fields are mutable on purpose: the sheet mutates them inside `setState`.
/// Directives the sheet does not expose (DRAM min, UCLAMP max, GPU min/max,
/// unknown extra directives) are preserved from the original value when
/// converting back.
class DirectivesDraft {
  DirectivesDraft.from(AppDirectives? source)
    : gbe = source?.gbe == 1,
      chargeBypass = source?.chargeBypass == true,
      disableThermal = source?.disableThermal == true,
      touchGameMode = source?.touchGameMode == true,
      renderBoost = source?.renderBoost == 1,
      trimBg = source?.trimBg == true,
      gentleCharge = source?.gentleCharge,
      fps = source?.fps;

  bool gbe;
  bool chargeBypass;
  bool disableThermal;
  bool touchGameMode;
  bool renderBoost;
  bool trimBg;
  int? gentleCharge;
  int? fps;

  int get activeCount =>
      [
        gbe,
        chargeBypass,
        disableThermal,
        touchGameMode,
        renderBoost,
        trimBg,
        gentleCharge != null,
        fps != null,
      ].where((active) => active).length;

  bool differsFrom(DirectivesDraft other) =>
      gbe != other.gbe ||
      chargeBypass != other.chargeBypass ||
      disableThermal != other.disableThermal ||
      touchGameMode != other.touchGameMode ||
      renderBoost != other.renderBoost ||
      trimBg != other.trimBg ||
      gentleCharge != other.gentleCharge ||
      fps != other.fps;

  void clear() {
    gbe = false;
    chargeBypass = false;
    disableThermal = false;
    touchGameMode = false;
    renderBoost = false;
    trimBg = false;
    gentleCharge = null;
    fps = null;
  }

  /// [base] supplies the directives that are not editable here.
  AppDirectives toDirectives({AppDirectives? base}) => AppDirectives(
    gbe: gbe ? 1 : null,
    chargeBypass: chargeBypass ? true : null,
    disableThermal: disableThermal ? true : null,
    touchGameMode: touchGameMode ? true : null,
    trimBg: trimBg ? true : null,
    dramMin: base?.dramMin,
    uclampMax: base?.uclampMax,
    gentleCharge: gentleCharge,
    renderBoost: renderBoost ? 1 : null,
    fps: fps,
    gpuMin: base?.gpuMin,
    gpuMax: base?.gpuMax,
    extraDirectives: base?.extraDirectives ?? const [],
  );
}
