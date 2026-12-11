import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';

/// The one chrome every screen shares: wordmark, context, live state.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    this.context,
    this.trailing,
    this.live = false,
    this.statusLabel,
  });

  final Widget? context;
  final Widget? trailing;
  final bool live;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppPalette.bg,
        border: Border(bottom: BorderSide(color: AppPalette.hairline)),
      ),
      child: Row(
        children: <Widget>[
          Container(width: 10, height: 10, color: AppPalette.accent),
          const SizedBox(width: AppSpacing.md),
          Text(
            'GHOST RACE',
            style: AppType.micro.copyWith(color: AppPalette.textPrimary, letterSpacing: 2.4),
          ),
          const SizedBox(width: AppSpacing.md),
          const Hairline(vertical: true),
          const SizedBox(width: AppSpacing.md),
          if (this.context != null) Flexible(child: this.context!),
          const Spacer(),
          if (trailing != null) ...<Widget>[
            trailing!,
            const SizedBox(width: AppSpacing.lg),
          ],
          StatusDot(active: live),
          const SizedBox(width: AppSpacing.sm),
          MicroLabel(statusLabel ?? (live ? 'Live' : 'Codeforces API')),
        ],
      ),
    );
  }
}
