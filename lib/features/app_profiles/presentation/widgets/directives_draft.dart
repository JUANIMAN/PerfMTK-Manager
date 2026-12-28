import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/system/data/models/profile.dart';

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
      renderBoost = source?.renderBoost,
      trimBg = source?.trimBg == true,
      gentleCharge = source?.gentleCharge,
      fps = source?.fps,
      downscalePct = source?.downscalePct;

  bool gbe;
  bool chargeBypass;
  bool disableThermal;
  bool touchGameMode;
  int? renderBoost; // null = profile default, 0 = explicit opt-out, 1 = explicit opt-in
  bool trimBg;
  int? gentleCharge;
  int? fps;
  int? downscalePct;

  int get activeCount =>
      [
        gbe,
        chargeBypass,
        disableThermal,
        touchGameMode,
        renderBoost != null,
        trimBg,
        gentleCharge != null,
        fps != null,
        downscalePct != null,
      ].where((active) => active).length;

  /// Matches `profile_engine.c`:
  /// `s_render_boost_enabled = (profile == performance || gbe == 1) && !(render_boost == 0)`.
  bool isRenderBoostEnabledFor(ProfileType? profile) {
    if (renderBoost == 0) return false;
    if (renderBoost == 1) return true;
    return profile == ProfileType.performance || gbe;
  }

  /// Toggles Render Boost while emitting explicit `0` only when opting out of
  /// a profile that enables it by default (`performance` or `gbe=1`).
  void toggleRenderBoostFor(ProfileType? profile) {
    final defaultOn = profile == ProfileType.performance || gbe;
    final currentlyOn = isRenderBoostEnabledFor(profile);
    if (currentlyOn) {
      renderBoost = defaultOn ? 0 : null;
    } else {
      renderBoost = defaultOn ? null : 1;
    }
  }

  bool differsFrom(DirectivesDraft other) =>
      gbe != other.gbe ||
      chargeBypass != other.chargeBypass ||
      disableThermal != other.disableThermal ||
      touchGameMode != other.touchGameMode ||
      renderBoost != other.renderBoost ||
      trimBg != other.trimBg ||
      gentleCharge != other.gentleCharge ||
      fps != other.fps ||
      downscalePct != other.downscalePct;

  void clear() {
    gbe = false;
    chargeBypass = false;
    disableThermal = false;
    touchGameMode = false;
    renderBoost = null;
    trimBg = false;
    gentleCharge = null;
    fps = null;
    downscalePct = null;
  }

  /// [base] supplies the directives that are not editable here.
  AppDirectives toDirectives({AppDirectives? base, ProfileType? profile}) {
    final effectiveRenderBoost =
        (profile != null &&
                renderBoost == 0 &&
                profile != ProfileType.performance &&
                !gbe)
            ? null
            : renderBoost;
    return AppDirectives(
      gbe: gbe ? 1 : null,
      chargeBypass: chargeBypass ? true : null,
      disableThermal: disableThermal ? true : null,
      touchGameMode: touchGameMode ? true : null,
      trimBg: trimBg ? true : null,
      dramMin: base?.dramMin,
      uclampMax: base?.uclampMax,
      gentleCharge: gentleCharge,
      renderBoost: effectiveRenderBoost,
      fps: fps,
      gpuMin: base?.gpuMin,
      gpuMax: base?.gpuMax,
      gedKpi: base?.gedKpi,
      downscalePct: downscalePct,
      extraDirectives: base?.extraDirectives ?? const [],
    );
  }
}
