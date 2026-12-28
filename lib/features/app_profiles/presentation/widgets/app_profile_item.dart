import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_icon_image.dart';
import 'package:manager/features/app_profiles/presentation/widgets/profile_selection_sheet.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';

/// Dual-mode V3 row for per-application performance rules:
/// - Configured apps render as standalone gradient-washed rule cards with quiet
///   monochrome override metadata.
/// - Unconfigured apps render as compact joined catalog rows with a `+` icon.
class AppProfileItem extends StatelessWidget {
  final AppInfo app;
  final ProfileType? currentProfile;
  final AppDirectives? currentDirectives;
  final bool isSystemApp;
  final bool hasHardwareBypass;
  final int maxDisplayFps;
  final bool hasGbe;
  final bool hasGameDownscale;
  final bool isFirst;
  final bool isLast;
  final void Function(ProfileType? profile, AppDirectives? directives)
      onProfileSelected;

  const AppProfileItem({
    super.key,
    required this.app,
    required this.currentProfile,
    this.currentDirectives,
    this.isSystemApp = false,
    this.hasHardwareBypass = false,
    this.maxDisplayFps = 120,
    this.hasGbe = true,
    this.hasGameDownscale = false,
    this.isFirst = true,
    this.isLast = true,
    required this.onProfileSelected,
  });

  @override
  Widget build(BuildContext context) {
    final profile = currentProfile;
    if (profile != null) {
      return _buildRuleCard(context, profile);
    }
    return _buildCatalogRow(context);
  }

  Widget _buildRuleCard(BuildContext context, ProfileType profile) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, profile);
    final badgeLabel = ProfileUtils.shortNameFor(context, profile);
    final directivesSummary = _formatDirectivesSummary();

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: pc.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: pc.border, width: 1.0),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.42],
                    colors: [
                      color.withValues(alpha: 0.09),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showProfileSelectionBottomSheet(context),
                    splashColor: color.withValues(alpha: 0.10),
                    highlightColor: color.withValues(alpha: 0.04),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 3.5,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 11),
                          _buildAppIcon(context, size: 42, radius: 10),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1.5),
                                Text(
                                  app.packageName,
                                  style: CockpitMono.style(
                                    context,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (directivesSummary != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    directivesSummary,
                                    style: CockpitMono.style(
                                      context,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant.withValues(
                                        alpha: 0.88,
                                      ),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          CockpitChip(
                            icon: ProfileUtils.iconFor(profile),
                            label: badgeLabel,
                            backgroundColor: color.withValues(alpha: 0.12),
                            borderColor: color.withValues(alpha: 0.38),
                            foregroundColor: color,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            radius: 9,
                            fontSize: 10.5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(height: 1.0, color: pc.specularLip),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogRow(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    final borderRadius = BorderRadius.vertical(
      top: Radius.circular(isFirst ? 20.0 : 0.0),
      bottom: Radius.circular(isLast ? 20.0 : 0.0),
    );

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: pc.panel,
          borderRadius: borderRadius,
          border: Border(
            top: BorderSide(color: pc.border, width: 1.0),
            left: BorderSide(color: pc.border, width: 1.0),
            right: BorderSide(color: pc.border, width: 1.0),
            bottom: isLast
                ? BorderSide(color: pc.border, width: 1.0)
                : BorderSide.none,
          ),
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showProfileSelectionBottomSheet(context),
                  splashColor: pc.accent.withValues(alpha: 0.08),
                  highlightColor: pc.accent.withValues(alpha: 0.03),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        _buildAppIcon(context, size: 36, radius: 9),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                app.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 1),
                              Text(
                                app.packageName,
                                style: CockpitMono.style(
                                  context,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: cs.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant.withValues(alpha: 0.65),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isFirst)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Container(height: 1.0, color: pc.specularLip),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _formatDirectivesSummary() {
    final dirs = currentDirectives;
    if (dirs == null) return null;
    final tags = <String>[
      if (dirs.fps != null) '${dirs.fps} FPS',
      if (dirs.downscalePct != null) '${dirs.downscalePct}%',
      if (dirs.gbe == 1) 'GBE',
      if (dirs.renderBoost == 1) 'VIP',
      if (dirs.renderBoost == 0) 'VIP OFF',
      if (dirs.touchGameMode == true) 'Touch',
      if (dirs.trimBg == true) 'Trim BG',
      if (dirs.disableThermal == true) 'Thermal OFF',
      if (dirs.chargeBypass == true)
        (hasHardwareBypass ? 'HW Bypass' : 'Fast Chg'),
      if (dirs.gentleCharge != null && dirs.gentleCharge! > 0)
        'Gentle ${dirs.gentleCharge}mA',
    ];
    if (tags.isEmpty) return null;
    if (tags.length <= 4) return tags.join(' · ');
    return '${tags.take(4).join(' · ')} · +${tags.length - 4}';
  }

  Widget _buildAppIcon(
    BuildContext context, {
    required double size,
    required double radius,
  }) {
    final pc = context.perfColors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: AppIconImage(
            packageName: app.packageName,
            initialIcon: app.icon,
            size: size,
          ),
        ),
        if (isSystemApp)
          Positioned(
            bottom: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: pc.panel,
                shape: BoxShape.circle,
                border: Border.all(color: pc.border, width: 1),
              ),
              child: Icon(
                Icons.security_rounded,
                size: 9,
                color: pc.accent,
              ),
            ),
          ),
      ],
    );
  }

  void _showProfileSelectionBottomSheet(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: context.perfColors.inset,
      builder: (_) => ProfileSelectionSheet(
        app: app,
        currentProfile: currentProfile,
        currentDirectives: currentDirectives,
        isSystemApp: isSystemApp,
        hasHardwareBypass: hasHardwareBypass,
        maxDisplayFps: maxDisplayFps,
        hasGbe: hasGbe,
        hasGameDownscale: hasGameDownscale,
        onProfileSelected: (profile, directives) {
          onProfileSelected(profile, directives);
        },
      ),
    );
  }
}
