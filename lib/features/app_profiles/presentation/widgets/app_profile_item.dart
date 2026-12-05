import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/app_info.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/features/app_profiles/data/app_profile.dart';
import 'package:manager/features/app_profiles/presentation/widgets/app_icon_image.dart';
import 'package:manager/features/app_profiles/presentation/widgets/profile_selection_sheet.dart';
import 'package:manager/features/profiles/presentation/widgets/profile_utils.dart';
import 'package:manager/features/system/data/models/profile.dart';
import 'package:manager/l10n/l10n.dart';

/// Unified machined matrix row for per-application profile & directive overrides.
/// Visually joins into one continuous container when [isFirst] / [isLast] are passed.
class AppProfileItem extends StatelessWidget {
  final AppInfo app;
  final ProfileType? currentProfile;
  final AppDirectives? currentDirectives;
  final bool isSystemApp;
  final bool hasHardwareBypass;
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
    this.isFirst = true,
    this.isLast = true,
    required this.onProfileSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;
    final color = ProfileUtils.colorForContext(context, currentProfile);
    final isConfigured = currentProfile != null;

    final borderRadius = BorderRadius.vertical(
      top: Radius.circular(isFirst ? 20.0 : 0.0),
      bottom: Radius.circular(isLast ? 20.0 : 0.0),
    );

    final badgeLabel = isConfigured
        ? ProfileUtils.shortNameFor(context, currentProfile!)
        : context.l10n.defaultProfile;

    final directiveTags = _collectDirectiveTags();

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
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showProfileSelectionBottomSheet(context),
              splashColor: color.withValues(alpha: 0.10),
              highlightColor: color.withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // Profile Indicator Bar (3.5x32)
                    Container(
                      width: 3.5,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isConfigured ? color : pc.track,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacing10),

                    // Rounded-10 App Icon
                    _buildAppIcon(context),
                    const SizedBox(width: AppConstants.spacing12),

                    // Name, Monospace Package ID & Compact Directive Tags
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 13.5,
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
                          if (directiveTags.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: directiveTags
                                  .map(
                                    (tag) => CockpitChip(
                                      label: tag,
                                      foregroundColor: cs.onSurfaceVariant,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      radius: 6,
                                      fontSize: 9.5,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacing8),

                    // Right Bordered Profile Mono Badge
                    CockpitChip(
                      label: badgeLabel,
                      backgroundColor: isConfigured
                          ? color.withValues(alpha: 0.11)
                          : pc.chip,
                      borderColor: isConfigured
                          ? color.withValues(alpha: 0.40)
                          : pc.border,
                      foregroundColor:
                          isConfigured ? color : cs.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      radius: 8,
                      fontSize: 10.5,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<String> _collectDirectiveTags() {
    final dirs = currentDirectives;
    if (dirs == null) return const [];
    final all = <String>[
      if (dirs.fps != null) '${dirs.fps} FPS',
      if (dirs.gbe == 1) 'GBE',
      if (dirs.renderBoost == 1) 'VIP',
      if (dirs.touchGameMode == true) 'Touch',
      if (dirs.chargeBypass == true)
        (hasHardwareBypass ? 'HW Bypass' : 'Fast Chg'),
      if (dirs.disableThermal == true) 'Thermal OFF',
      if (dirs.gentleCharge != null && dirs.gentleCharge! > 0)
        'Gentle ${dirs.gentleCharge}mA',
    ];
    if (all.length <= 3) return all;
    return [...all.take(3), '+${all.length - 3}'];
  }

  Widget _buildAppIcon(BuildContext context) {
    final pc = context.perfColors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AppIconImage(
            packageName: app.packageName,
            initialIcon: app.icon,
            size: 40,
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
      builder: (_) => ProfileSelectionSheet(
        app: app,
        currentProfile: currentProfile,
        currentDirectives: currentDirectives,
        isSystemApp: isSystemApp,
        hasHardwareBypass: hasHardwareBypass,
        onProfileSelected: (profile, directives) {
          onProfileSelected(profile, directives);
        },
      ),
    );
  }
}
