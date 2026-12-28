import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_icon_image.dart';
import 'package:manager/features/app_profiles/presentation/widgets/directives_draft.dart';
import 'package:manager/features/app_profiles/presentation/widgets/profile_sheet_controls.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

/// Opción 1 — "Machined Cockpit Groups": evolves V3.8 with a seamless profile
/// header wash, 4 stacked Drive-Mode mini-tiles, and 2 machined domain panels
/// (`Performance & Display` + `Power & Charging`) with recessed segmented rails.
class ProfileSelectionSheet extends StatefulWidget {
  final AppInfo app;
  final ProfileType? currentProfile;
  final AppDirectives? currentDirectives;
  final bool isSystemApp;
  final bool hasHardwareBypass;
  final int maxDisplayFps;
  final bool hasGbe;
  final bool hasGameDownscale;
  final void Function(ProfileType? profile, AppDirectives? directives)
      onProfileSelected;

  const ProfileSelectionSheet({
    super.key,
    required this.app,
    required this.currentProfile,
    this.currentDirectives,
    this.isSystemApp = false,
    this.hasHardwareBypass = false,
    this.maxDisplayFps = 120,
    this.hasGbe = true,
    this.hasGameDownscale = false,
    required this.onProfileSelected,
  });

  @override
  State<ProfileSelectionSheet> createState() => _ProfileSelectionSheetState();
}

class _ProfileSelectionSheetState extends State<ProfileSelectionSheet> {
  late ProfileType? _selectedProfile;
  late final DirectivesDraft _initialDraft;
  late final DirectivesDraft _draft;

  @override
  void initState() {
    super.initState();
    _selectedProfile = widget.currentProfile;
    _initialDraft = DirectivesDraft.from(widget.currentDirectives);
    _draft = DirectivesDraft.from(widget.currentDirectives);
  }

  bool get _hasChanges {
    if (_selectedProfile != widget.currentProfile) return true;
    if (_selectedProfile == null) return false;
    return _draft.differsFrom(_initialDraft);
  }

  void _selectProfile(ProfileType profile) {
    HapticFeedback.selectionClick();
    setState(() => _selectedProfile = profile);
  }

  void _selectDefault() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedProfile = null;
      _draft.clear();
    });
  }

  void _clearDirectives() {
    HapticFeedback.lightImpact();
    setState(_draft.clear);
  }

  void _commitAndClose() {
    HapticFeedback.lightImpact();
    if (_hasChanges) {
      if (_selectedProfile == null) {
        widget.onProfileSelected(null, null);
      } else {
        final directives = _draft.toDirectives(
          base: widget.currentDirectives,
          profile: _selectedProfile,
        );
        widget.onProfileSelected(
          _selectedProfile,
          directives.isEmpty ? null : directives,
        );
      }
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final pc = context.perfColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            Divider(height: 1, color: pc.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileRow(context),
                    if (_selectedProfile == null)
                      _buildDefaultNotice(context)
                    else
                      _buildOverridesBody(context),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: pc.border),
            SheetActionFooter(
              hasChanges: _hasChanges,
              onCancel: () => Navigator.of(context).pop(),
              onCommit: _commitAndClose,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final isDefault = _selectedProfile == null;
    final profileColor = _selectedProfile != null
        ? ProfileUtils.colorForContext(context, _selectedProfile!)
        : null;

    return AnimatedContainer(
      duration: AppConstants.animationFast,
      decoration: BoxDecoration(
        gradient: profileColor != null
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  profileColor.withValues(alpha: 0.11),
                  Colors.transparent,
                ],
              )
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 10),
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: pc.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AppIconImage(
                        packageName: widget.app.packageName,
                        initialIcon: widget.app.icon,
                        size: 40,
                      ),
                    ),
                    if (widget.isSystemApp)
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: pc.panel,
                            shape: BoxShape.circle,
                            border: Border.all(color: pc.border, width: 1.0),
                          ),
                          child: Icon(
                            Icons.security_rounded,
                            size: 10,
                            color: pc.accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.app.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1.5),
                      Text(
                        widget.app.packageName,
                        style: CockpitMono.style(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (isDefault)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text(
                      context.l10n.defaultShort,
                      style: CockpitMono.style(
                        context,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  )
                else
                  Material(
                    color: pc.panel,
                    borderRadius: BorderRadius.circular(9),
                    child: InkWell(
                      onTap: _selectDefault,
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: pc.border, width: 1.0),
                        ),
                        child: Text(
                          context.l10n.defaultShort,
                          style: CockpitMono.style(
                            context,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < ProfileType.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          Expanded(
            child: _buildProfileTile(context, ProfileType.values[i]),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileTile(BuildContext context, ProfileType profile) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;
    final color = ProfileUtils.colorForContext(context, profile);
    final selected = _selectedProfile == profile;

    return Semantics(
      button: true,
      selected: selected,
      label: ProfileUtils.nameFor(context, profile),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectProfile(profile),
          borderRadius: BorderRadius.circular(12),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.14) : pc.panel,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : pc.border,
                width: selected ? 1.3 : 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  ProfileUtils.iconFor(profile),
                  size: 16,
                  color: selected ? color : cs.onSurfaceVariant,
                ),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    ProfileUtils.shortNameFor(context, profile),
                    style: CockpitMono.style(
                      context,
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected ? color : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultNotice(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: MachinedPanel(
        radius: 16,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.defaultProfileDesc,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.selectProfileHint,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverridesBody(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.appOverridesShort.toUpperCase(),
                style: CockpitMono.style(
                  context,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_draft.activeCount > 0)
              InkWell(
                onTap: _clearDirectives,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Text(
                    context.l10n.appOverridesClear,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: pc.hot,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _buildPerfDisplayPanel(context),
        const SizedBox(height: 10),
        _buildPowerChargingPanel(context),
      ],
    );
  }

  Widget _buildPerfDisplayPanel(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final maxFps = widget.maxDisplayFps > 0 ? widget.maxDisplayFps : 120;
    final fpsOptions = <({int? value, String label})>[
      const (value: null, label: 'Auto'),
      const (value: 60, label: '60 FPS'),
      if (maxFps >= 90) const (value: 90, label: '90 FPS'),
      if (maxFps >= 120) const (value: 120, label: '120 FPS'),
      if (maxFps >= 144) const (value: 144, label: '144 FPS'),
    ];
    final effectiveFps = fpsOptions.any((o) => o.value == _draft.fps)
        ? _draft.fps
        : null;

    final toggleTiles = <Widget>[
      if (widget.hasGbe)
        SheetToggleTile(
          icon: Icons.sports_esports_rounded,
          title: 'Game Turbo (GBE)',
          spec: context.l10n.specGpuTurbo,
          active: _draft.gbe,
          accent: pc.accent,
          onTap: () => setState(() => _draft.gbe = !_draft.gbe),
        ),
      SheetToggleTile(
        icon: Icons.touch_app_rounded,
        title: context.l10n.touchBoosterTitle,
        spec: context.l10n.specTouchPolling,
        active: _draft.touchGameMode,
        accent: pc.accent,
        onTap: () =>
            setState(() => _draft.touchGameMode = !_draft.touchGameMode),
      ),
      SheetToggleTile(
        icon: Icons.rocket_launch_rounded,
        title: context.l10n.renderBoost,
        spec: context.l10n.specRenderPin,
        active: _draft.isRenderBoostEnabledFor(_selectedProfile),
        accent: pc.accent,
        onTap: () =>
            setState(() => _draft.toggleRenderBoostFor(_selectedProfile)),
      ),
      SheetToggleTile(
        icon: Icons.cleaning_services_rounded,
        title: context.l10n.trimBgTitle,
        spec: context.l10n.specTrimBg,
        active: _draft.trimBg,
        accent: pc.warm,
        onTap: () => setState(() => _draft.trimBg = !_draft.trimBg),
      ),
      SheetToggleTile(
        icon: Icons.local_fire_department_rounded,
        title: context.l10n.thermalBypassTitle.split(' (').first,
        spec: context.l10n.specThermalOff,
        active: _draft.disableThermal,
        accent: pc.hot,
        onTap: () =>
            setState(() => _draft.disableThermal = !_draft.disableThermal),
      ),
    ];

    return MachinedPanel(
      radius: 16,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.perfDisplaySection.toUpperCase(),
            style: CockpitMono.style(
              context,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.85,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SheetSegmentedRail<int?>(
            selected: effectiveFps,
            options: fpsOptions,
            onSelected: (val) => setState(() => _draft.fps = val),
          ),
          if (widget.hasGameDownscale) ..._buildDownscaleControls(context),
          for (var i = 0; i < toggleTiles.length; i += 2) ...[
            SizedBox(height: i == 0 ? 10 : 8),
            Row(
              children: [
                Expanded(child: toggleTiles[i]),
                if (i + 1 < toggleTiles.length) ...[
                  const SizedBox(width: 8),
                  Expanded(child: toggleTiles[i + 1]),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildDownscaleControls(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const presetPcts = {85, 75, 70, 60, 50};
    bool isCustomStep(int? pct) =>
        pct != null &&
        !presetPcts.contains(pct) &&
        pct >= 30 &&
        pct <= 90 &&
        pct % 5 == 0;
    final customPct = isCustomStep(_initialDraft.downscalePct)
        ? _initialDraft.downscalePct
        : (isCustomStep(_draft.downscalePct) ? _draft.downscalePct : null);
    final downscaleOptions = <({int? value, String label})>[
      const (value: null, label: '100%'),
      const (value: 85, label: '85%'),
      const (value: 75, label: '75%'),
      const (value: 70, label: '70%'),
      const (value: 60, label: '60%'),
      const (value: 50, label: '50%'),
      if (customPct != null)
        (value: customPct, label: context.l10n.downscaleCustom(customPct)),
    ];
    final effectiveDownscale =
        downscaleOptions.any((o) => o.value == _draft.downscalePct)
            ? _draft.downscalePct
            : null;

    return [
      const SizedBox(height: 10),
      Text(
        context.l10n.downscaleTitle.toUpperCase(),
        style: CockpitMono.style(
          context,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.85,
          color: cs.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 7),
      SheetSegmentedRail<int?>(
        selected: effectiveDownscale,
        options: downscaleOptions,
        onSelected: (val) => setState(() => _draft.downscalePct = val),
      ),
      const SizedBox(height: 5),
      Text(
        context.l10n.downscaleHint,
        style: TextStyle(
          fontSize: 10.5,
          height: 1.3,
          color: cs.onSurfaceVariant,
        ),
      ),
    ];
  }

  Widget _buildPowerChargingPanel(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final bypassActive = _draft.chargeBypass;
    final bypassTitle = widget.hasHardwareBypass
        ? context.l10n.hwChargeBypassTitle
        : context.l10n.smartFastChargeTitle;
    final bypassSpec = widget.hasHardwareBypass
        ? context.l10n.specDirectAc
        : context.l10n.specFastCharge;

    return MachinedPanel(
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _draft.chargeBypass = !_draft.chargeBypass);
              },
              splashColor: pc.accent.withValues(alpha: 0.10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.powerChargingSection.toUpperCase(),
                      style: CockpitMono.style(
                        context,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.85,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: bypassActive
                                ? pc.accent.withValues(alpha: 0.14)
                                : pc.inset,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: bypassActive
                                  ? pc.accent.withValues(alpha: 0.35)
                                  : pc.border,
                              width: 1.0,
                            ),
                          ),
                          child: Icon(
                            Icons.bolt_rounded,
                            size: 15,
                            color: bypassActive
                                ? pc.accent
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bypassTitle,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 1),
                              Text(
                                bypassSpec,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CockpitSwitch(
                          value: bypassActive,
                          semanticLabel: bypassTitle,
                          onChanged: (val) =>
                              setState(() => _draft.chargeBypass = val),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Divider(height: 1, color: pc.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.gentleCharge.toUpperCase(),
                  style: CockpitMono.style(
                    context,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.85,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 7),
                SheetSegmentedRail<int?>(
                  selected: _draft.gentleCharge,
                  options: const [
                    (value: null, label: 'Off'),
                    (value: 500, label: '500mA'),
                    (value: 1000, label: '1000mA'),
                    (value: 1500, label: '1500mA'),
                  ],
                  onSelected: (val) =>
                      setState(() => _draft.gentleCharge = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
