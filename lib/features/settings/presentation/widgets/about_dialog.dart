import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:manager/core/design/design.dart';
import 'package:manager/l10n/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// V3 machined instrumentation About dialog for PerfMTK Manager.
class CustomAboutDialog extends StatefulWidget {
  const CustomAboutDialog({super.key});

  @override
  State<CustomAboutDialog> createState() => _CustomAboutDialogState();
}

class _CustomAboutDialogState extends State<CustomAboutDialog>
    with SingleTickerProviderStateMixin, EntryAnimationMixin {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _getInfo();
    initEntryAnimation(duration: AppConstants.animationNormal);
  }

  @override
  void dispose() {
    disposeEntryAnimation();
    super.dispose();
  }

  Future<void> _getInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _version = packageInfo.version;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return buildWithEntryAnimation(
      Dialog(
        backgroundColor: pc.panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: pc.border, width: 1.0),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DotMatrixLayer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: pc.inset,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: pc.border, width: 1.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/icon/icon.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'PerfMTK Manager',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_version.isNotEmpty)
                      CockpitChip(
                        label: context.l10n.appVersionLabel(_version),
                        backgroundColor: pc.accent.withValues(alpha: 0.14),
                        borderColor: pc.accent.withValues(alpha: 0.40),
                        foregroundColor: pc.accent,
                      ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: pc.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  Text(
                    context.l10n.aboutDescription,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.45,
                      fontSize: 12.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  _buildMetaRow(
                    context,
                    Icons.memory_rounded,
                    context.l10n.compDevices,
                    'MediaTek™',
                  ),
                  const SizedBox(height: 8),
                  _buildMetaRow(
                    context,
                    Icons.code_rounded,
                    context.l10n.developer,
                    'JUANIMAN',
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: pc.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      context,
                      'GitHub',
                      Icons.code_rounded,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        launchUrlString(
                          'https://github.com/JUANIMAN/PerfMTK-Manager',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildActionButton(
                      context,
                      'Telegram',
                      Icons.telegram_rounded,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        launchUrlString('https://t.me/RePerfMTK');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final pc = context.perfColors;

    return RecessedInset(
      radius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 17, color: pc.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: CockpitMono.style(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    final pc = context.perfColors;
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: pc.inset,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: pc.border, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: pc.accent),
              const SizedBox(width: 7),
              Text(
                label,
                style: CockpitMono.style(
                  context,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
