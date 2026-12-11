import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/ghost_timeline.dart';
import '../../domain/entities/race_snapshot.dart';

/// The whole round on one axis: the ghost's solves above the line, yours below,
/// the last quarter shaded because that is where the race is decided.
class TimelineStrip extends StatelessWidget {
  const TimelineStrip({
    super.key,
    required this.durationSeconds,
    required this.elapsedSeconds,
    required this.ghostEvents,
    required this.teamSolves,
    required this.maxPoints,
  });

  final int durationSeconds;
  final int elapsedSeconds;
  final List<GhostEvent> ghostEvents;
  final List<TeamSolve> teamSolves;
  final double maxPoints;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: CustomPaint(
        painter: _TimelinePainter(
          durationSeconds: durationSeconds,
          elapsedSeconds: elapsedSeconds,
          ghostEvents: ghostEvents,
          teamSolves: teamSolves,
          maxPoints: maxPoints,
        ),
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({
    required this.durationSeconds,
    required this.elapsedSeconds,
    required this.ghostEvents,
    required this.teamSolves,
    required this.maxPoints,
  });

  final int durationSeconds;
  final int elapsedSeconds;
  final List<GhostEvent> ghostEvents;
  final List<TeamSolve> teamSolves;
  final double maxPoints;

  @override
  void paint(Canvas canvas, Size size) {
    if (durationSeconds <= 0) return;

    const double baseline = 40;
    final double width = size.width;
    double xFor(int seconds) => (seconds / durationSeconds).clamp(0.0, 1.0) * width;

    canvas.drawRect(
      Rect.fromLTRB(width * 0.75, 12, width, 68),
      Paint()..color = AppPalette.surfaceRaised,
    );

    canvas.drawRect(Rect.fromLTRB(0, baseline, width, baseline + 1), Paint()..color = AppPalette.hairline);
    canvas.drawRect(
      Rect.fromLTRB(0, baseline, xFor(elapsedSeconds), baseline + 1),
      Paint()..color = AppPalette.hairlineStrong,
    );

    final Paint tick = Paint()..color = AppPalette.hairline;
    for (int i = 1; i < 8; i++) {
      final double x = width * i / 8;
      canvas.drawRect(Rect.fromLTRB(x, baseline - 3, x + 1, baseline + 4), tick);
    }

    final Paint ghostPaint = Paint()..color = AppPalette.ghost.withValues(alpha: 0.85);
    for (final GhostEvent event in ghostEvents) {
      final double x = xFor(event.atSeconds);
      final double height = 10 + 18 * (maxPoints <= 0 ? 0.3 : (event.points / maxPoints).clamp(0.0, 1.0));
      canvas.drawRect(Rect.fromLTRB(x, baseline - height, x + 1.5, baseline - 1), ghostPaint);
      canvas.drawRect(Rect.fromLTRB(x - 1.5, baseline - height - 3, x + 3, baseline - height), ghostPaint);
    }

    final Paint teamPaint = Paint()..color = AppPalette.accent;
    for (final TeamSolve solve in teamSolves) {
      final double x = xFor(solve.atSeconds);
      final double height = 10 + 18 * (maxPoints <= 0 ? 0.3 : (solve.points / maxPoints).clamp(0.0, 1.0));
      canvas.drawRect(Rect.fromLTRB(x, baseline + 1, x + 2, baseline + 1 + height), teamPaint);
      canvas.drawRect(Rect.fromLTRB(x - 1.5, baseline + 1 + height, x + 3.5, baseline + 4 + height), teamPaint);
    }

    final double playhead = xFor(elapsedSeconds);
    canvas.drawRect(
      Rect.fromLTRB(playhead, 10, playhead + 1, 66),
      Paint()..color = AppPalette.accent.withValues(alpha: 0.55),
    );
    final Path head = Path()
      ..moveTo(playhead - 3.5, 66)
      ..lineTo(playhead + 4.5, 66)
      ..lineTo(playhead + 0.5, 71)
      ..close();
    canvas.drawPath(head, Paint()..color = AppPalette.accent);

    canvas.drawRect(Rect.fromLTRB(0, 10, 1, 66), Paint()..color = AppPalette.hairline);
    canvas.drawRect(Rect.fromLTRB(math.max(0, width - 1), 10, width, 66), Paint()..color = AppPalette.hairline);
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter oldDelegate) {
    return oldDelegate.elapsedSeconds != elapsedSeconds ||
        oldDelegate.ghostEvents.length != ghostEvents.length ||
        oldDelegate.teamSolves.length != teamSolves.length;
  }
}
