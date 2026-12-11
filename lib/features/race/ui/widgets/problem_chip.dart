import 'package:flutter/material.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';

/// A problem, as a compact chip: index, and either the solve time or the points
/// still on the table.
class ProblemChip extends StatelessWidget {
  const ProblemChip({
    super.key,
    required this.index,
    required this.solved,
    required this.color,
    this.solveSeconds,
    this.points,
    this.highlighted = false,
    this.tooltip,
  });

  final String index;
  final bool solved;
  final Color color;
  final int? solveSeconds;
  final double? points;
  final bool highlighted;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final String? meta = solved && solveSeconds != null ? formatClock(solveSeconds!) : null;

    final Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      decoration: BoxDecoration(
        color: solved ? color.withValues(alpha: 0.14) : Colors.transparent,
        border: Border.all(
          color: highlighted
              ? color
              : solved
                  ? color.withValues(alpha: 0.5)
                  : AppPalette.hairline,
        ),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            index,
            style: AppType.numeric(11.5, color: solved ? color : AppPalette.textMuted, weight: FontWeight.w600),
          ),
          if (meta != null) ...<Widget>[
            const SizedBox(width: 5),
            Text(
              meta,
              style: AppType.numeric(10.5, color: AppPalette.textSecondary, weight: FontWeight.w400),
            ),
          ],
        ],
      ),
    );

    if (tooltip == null) return chip;
    return Tooltip(message: tooltip!, child: chip);
  }
}
