import 'package:flutter/material.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/contest.dart';
import '../../domain/entities/ghost_timeline.dart';
import '../../logic/race_session_state.dart';

/// What the ghost is doing, why it matters, and what it did before.
class GhostPanel extends StatelessWidget {
  const GhostPanel({super.key, required this.session});

  final RaceSessionReady session;

  @override
  Widget build(BuildContext context) {
    final GhostTimeline ghost = session.ghost;
    final GhostFocus? focus = session.snapshot.ghostFocus;
    final GhostEvent? next = session.snapshot.nextGhostEvent;
    final ContestProblem focusProblem =
        focus == null ? session.race.problems.first : session.race.problemByIndex(focus.problemIndex);

    return Panel(
      title: 'Ghost activity',
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(ghost.partyName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppType.title),
              ),
              MicroLabel(
                ghost.memberCount > 1 ? 'team of ${ghost.memberCount}' : 'rank #${ghost.partyRank}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppPalette.surfaceRaised,
              border: Border.all(color: focus?.isAttack == true ? AppPalette.hairlineStrong : AppPalette.hairline),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                MicroLabel(
                  focus == null
                      ? 'Idle'
                      : (focus.isAttack ? 'Pushing the hardest problem' : 'Working on'),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (focus == null)
                  Text(
                    'Nothing on the clock.',
                    style: AppType.body.copyWith(color: AppPalette.textMuted, fontSize: 11.5),
                  )
                else ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        focusProblem.index,
                        style: AppType.numeric(18, color: AppPalette.ghost, weight: FontWeight.w600),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          focusProblem.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.bodyStrong,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'for ${formatClock(session.elapsedSeconds - focus.sinceSeconds)}'
                    '${focus.rejectedAttempts > 0 ? ' · ${focus.rejectedAttempts} rejected' : ''}',
                    style: AppType.body.copyWith(color: AppPalette.textMuted, fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              MicroLabel('Next solve'),
              const SizedBox(width: AppSpacing.sm),
              if (next == null)
                Text('none left', style: AppType.body.copyWith(fontSize: 11.5))
              else ...<Widget>[
                Text(
                  '${next.problemIndex}  ·  ${formatClock(session.snapshot.secondsToNextGhostEvent ?? 0)}',
                  style: AppType.numeric(12, color: AppPalette.textPrimary),
                ),
                const Spacer(),
                Text('+${formatPoints(next.points)}', style: AppType.numeric(11.5, color: AppPalette.textMuted)),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Hairline(),
          const SizedBox(height: AppSpacing.md),
          for (final String note in ghost.notes)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.only(top: 5, right: AppSpacing.sm),
                    width: 3,
                    height: 3,
                    color: AppPalette.hairlineStrong,
                  ),
                  Expanded(
                    child: Text(
                      note,
                      style: AppType.body.copyWith(fontSize: 11.5, color: AppPalette.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
