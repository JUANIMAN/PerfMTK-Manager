import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_icon_image.dart';
import 'package:manager/features/app_profiles/presentation/widgets/directives_draft.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

class ProfileSelectionSheet extends StatefulWidget {
  final AppInfo app;
  final ProfileType? currentProfile;
  final AppDirectives? currentDirectives;
  final bool isSystemApp;
  final bool hasHardwareBypass;
  final void Function(ProfileType? profile, AppDirectives? directives)
      onProfileSelected;

  const ProfileSelectionSheet({
    super.key,
    required this.app,
    required this.currentProfile,
    this.currentDirectives,
    this.isSystemApp = false,
    this.hasHardwareBypass = false,
    required this.onProfileSelected,
  });

  @override
  State<ProfileSelectionSheet> createState() => _ProfileSelectionSheetState();
}

class _ProfileSelectionSheetState extends State<ProfileSelectionSheet> {
  late ProfileType? _selectedProfile;
  late final DirectivesDraft _draft;
  late bool _showDirectives;

  @override
  void initState() {
    super.initState();
    _selectedProfile = widget.currentProfile;
    _draft = DirectivesDraft.from(widget.currentDirectives);
    _showDirectives = widget.currentDirectives != null &&
        widget.currentDirectives!.isNotEmpty;
  }

  void _clearDirectives() {
    HapticFeedback.lightImpact();
    setState(_draft.clear);
    _apply(_selectedProfile);
  }

  void _apply(ProfileType? profile) {
    if (profile == null) {
      widget.onProfileSelected(null, null);
      return;
    }
    final directives = _draft.toDirectives(base: widget.currentDirectives);
    widget.onProfileSelected(profile, directives.isEmpty ? null : directives);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // App info header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      RecessedInset(
                        radius: 14,
                        padding: const EdgeInsets.all(3),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: AppIconImage(
                            packageName: widget.app.packageName,
                            initialIcon: widget.app.icon,
                            size: 44,
                          ),
                        ),
                      ),
                      if (widget.isSystemApp)
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: pc.panel,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: pc.accent.withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                            ),
                            child: Icon(
                              Icons.security_rounded,
                              size: 11,
                              color: pc.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.app.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.app.packageName,
                          style: CockpitMono.style(
                            context,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (widget.isSystemApp) ...[
                    const SizedBox(width: 8),
                    CockpitChip(
                      label: context.l10n.systemAppTag,
                      backgroundColor: pc.accent.withValues(alpha: 0.12),
                      borderColor: pc.accent.withValues(alpha: 0.35),
                      foregroundColor: pc.accent,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),
            Divider(height: 1, color: pc.border),
            const SizedBox(height: 10),

            // Profile selector deck (V3 2x2 tiles + compact Default reset)
            _buildProfileDeck(context),

            // Directives collapsible section
            if (_selectedProfile != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildOverridesAccordionHeader(context, cs),
              ),
              if (_showDirectives) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildDirectivesCard(context, cs),
                ),
              ],
            ],

            // Done action
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).pop();
                  },
                  child: Text(context.l10n.done),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildOverridesAccordionHeader(
    BuildContext context,
    ColorScheme cs,
  ) {
    final pc = context.perfColors;
    final count = _draft.activeCount;
    final hasActive = count > 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _showDirectives = !_showDirectives);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: pc.inset,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasActive ? pc.accent.withValues(alpha: 0.5) : pc.border,
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: (hasActive ? pc.accent : cs.onSurfaceVariant)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 17,
                  color: hasActive ? pc.accent : cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.appOverridesTitle,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      context.l10n.appOverridesSubtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CockpitChip(
                label: hasActive
                    ? '$count ${context.l10n.appOverridesActiveCount}'
                    : context.l10n.appOverridesInherited,
                backgroundColor: hasActive
                    ? pc.accent.withValues(alpha: 0.14)
                    : pc.chip,
                borderColor: hasActive
                    ? pc.accent.withValues(alpha: 0.4)
                    : pc.border,
                foregroundColor: hasActive ? pc.accent : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: _showDirectives ? 0.5 : 0.0,
                duration: AppConstants.animationFast,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirectivesCard(
    BuildContext context,
    ColorScheme cs,
  ) {
    final pc = context.perfColors;

    return RecessedInset(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: pc.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: pc.accent.withValues(alpha: 0.25),
                width: 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 15, color: pc.accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.appOverridesNotice,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (_draft.activeCount > 0) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _clearDirectives,
                    child: Text(
                      context.l10n.appOverridesReset,
                      style: CockpitMono.style(
                        context,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: pc.hot,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Section 1: Performance & Touch
          CockpitSectionHeader(
            title: context.l10n.perfAndTouchSection.toUpperCase(),
            color: pc.accent,
          ),
          const SizedBox(height: 10),
          _buildDirectiveRow(
            context: context,
            icon: Icons.sports_esports_rounded,
            iconColor: pc.clusterMid,
            title: context.l10n.gbeTitle,
            subtitle: context.l10n.gbeDirectiveSubtitle,
            value: _draft.gbe,
            onChanged: (v) {
              setState(() => _draft.gbe = v);
              _apply(_selectedProfile);
            },
          ),
          const SizedBox(height: 8),
          _buildDirectiveRow(
            context: context,
            icon: Icons.touch_app_rounded,
            iconColor: pc.powersavePlus,
            title: context.l10n.touchBoosterTitle,
            subtitle: context.l10n.touchBoosterSubtitle,
            value: _draft.touchGameMode,
            onChanged: (v) {
              setState(() => _draft.touchGameMode = v);
              _apply(_selectedProfile);
            },
          ),
          const SizedBox(height: 8),
          _buildDirectiveRow(
            context: context,
            icon: Icons.rocket_launch_rounded,
            iconColor: pc.performance,
            title: context.l10n.renderBoost,
            subtitle: context.l10n.renderBoostDesc,
            value: _draft.renderBoost,
            onChanged: (v) {
              setState(() => _draft.renderBoost = v);
              _apply(_selectedProfile);
            },
          ),

          const SizedBox(height: 14),
          Divider(height: 1, color: pc.border),
          const SizedBox(height: 12),

          // Section 2: Thermal & Charging
          CockpitSectionHeader(
            title: context.l10n.thermalChargeSection.toUpperCase(),
            color: pc.warm,
          ),
          const SizedBox(height: 10),
          _buildDirectiveRow(
            context: context,
            icon: Icons.local_fire_department_rounded,
            iconColor: pc.hot,
            title: context.l10n.thermalBypassTitle,
            subtitle: context.l10n.thermalBypassSubtitle,
            value: _draft.disableThermal,
            onChanged: (v) {
              setState(() => _draft.disableThermal = v);
              _apply(_selectedProfile);
            },
          ),
          const SizedBox(height: 8),
          _buildDirectiveRow(
            context: context,
            icon: Icons.bolt_rounded,
            iconColor: pc.warm,
            title: widget.hasHardwareBypass
                ? context.l10n.hwChargeBypassTitle
                : context.l10n.smartFastChargeTitle,
            subtitle: widget.hasHardwareBypass
                ? context.l10n.hwBypassDirectiveSubtitle
                : context.l10n.smartFastChargeDirectiveSubtitle,
            value: _draft.chargeBypass,
            onChanged: (v) {
              setState(() => _draft.chargeBypass = v);
              _apply(_selectedProfile);
            },
          ),
          const SizedBox(height: 10),
          CockpitSectionHeader(
            title: context.l10n.gentleCharge.toUpperCase(),
            color: pc.powersavePlus,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildGentleChargeChip(context, label: 'Off', value: null),
              const SizedBox(width: 6),
              _buildGentleChargeChip(context, label: '500mA', value: 500),
              const SizedBox(width: 6),
              _buildGentleChargeChip(context, label: '1000mA', value: 1000),
              const SizedBox(width: 6),
              _buildGentleChargeChip(context, label: '1500mA', value: 1500),
            ],
          ),

          const SizedBox(height: 14),
          Divider(height: 1, color: pc.border),
          const SizedBox(height: 12),

          // Section 3: FPS / Refresh Rate
          CockpitSectionHeader(
            title: context.l10n.fpsgoHeader.toUpperCase(),
            color: pc.live,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildFpsChip(context, label: 'Auto', value: null),
              const SizedBox(width: 6),
              _buildFpsChip(context, label: '60 FPS', value: 60),
              const SizedBox(width: 6),
              _buildFpsChip(context, label: '90 FPS', value: 90),
              const SizedBox(width: 6),
              _buildFpsChip(context, label: '120 FPS', value: 120),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDeck(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacing16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildCompactProfileTile(
                  context,
                  ProfileType.performance,
                ),
              ),
              const SizedBox(width: AppConstants.spacing8),
              Expanded(
                child: _buildCompactProfileTile(
                  context,
                  ProfileType.balanced,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing8),
          Row(
            children: [
              Expanded(
                child: _buildCompactProfileTile(
                  context,
                  ProfileType.powersave,
                ),
              ),
              const SizedBox(width: AppConstants.spacing8),
              Expanded(
                child: _buildCompactProfileTile(
                  context,
                  ProfileType.powersavePlus,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing8),
          _buildDefaultProfileTile(context),
        ],
      ),
    );
  }

  Widget _buildCompactProfileTile(BuildContext context, ProfileType profile) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, profile);
    final isSelected = _selectedProfile == profile;

    return Semantics(
      button: true,
      selected: isSelected,
      label: ProfileUtils.nameFor(context, profile),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedProfile = profile);
            _apply(profile);
          },
          borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: AnimatedContainer(
            duration: AppConstants.animationFast,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(AppConstants.spacing10),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.09) : pc.inset,
              borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
              border: Border.all(
                color: isSelected ? color : pc.border,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedContainer(
                      duration: AppConstants.animationFast,
                      width: 20,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: isSelected ? color : pc.track,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        ProfileUtils.tagFor(context, profile).toUpperCase(),
                        style: CockpitMono.style(
                          context,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacing8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ProfileUtils.cardNameFor(context, profile),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1.5),
                    Text(
                      ProfileUtils.cardSubtitleFor(context, profile),
                      style: CockpitMono.style(
                        context,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultProfileTile(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, null);
    final isSelected = _selectedProfile == null;

    return Semantics(
      button: true,
      selected: isSelected,
      label: context.l10n.defaultProfile,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedProfile = null);
            _apply(null);
            Navigator.of(context).pop();
          },
          borderRadius: BorderRadius.circular(12),
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.05),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.10) : pc.inset,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : pc.border,
                width: isSelected ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isSelected ? 0.18 : 0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color.withValues(alpha: isSelected ? 0.45 : 0.25),
                      width: 1.0,
                    ),
                  ),
                  child: Icon(
                    ProfileUtils.iconFor(null),
                    color: color,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.defaultProfile,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w700,
                          color: isSelected ? color : cs.onSurface,
                        ),
                      ),
                      Text(
                        context.l10n.defaultProfileDesc,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? color : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? color : pc.border,
                      width: isSelected ? 1.5 : 1.2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDirectiveRow({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: pc.border, width: 1.0),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CockpitSwitch(
          value: value,
          activeColor: iconColor,
          semanticLabel: title,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFpsChip(
    BuildContext context, {
    required String label,
    required int? value,
  }) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final isSelected = _draft.fps == value;
    final accentColor = pc.live;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _draft.fps = value);
          _apply(_selectedProfile);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? accentColor.withValues(alpha: 0.14) : pc.panel,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? accentColor : pc.border,
              width: isSelected ? 1.3 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: CockpitMono.style(
              context,
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? accentColor : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGentleChargeChip(
    BuildContext context, {
    required String label,
    required int? value,
  }) {
    final cs = Theme.of(context).colorScheme;
    final pc = context.perfColors;
    final isSelected = _draft.gentleCharge == value;
    final accentColor = pc.powersavePlus;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _draft.gentleCharge = value);
          _apply(_selectedProfile);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? accentColor.withValues(alpha: 0.14) : pc.panel,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? accentColor : pc.border,
              width: isSelected ? 1.3 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: CockpitMono.style(
              context,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? accentColor : cs.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

}
