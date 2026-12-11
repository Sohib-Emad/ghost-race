import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/contest.dart';
import '../../domain/entities/ghost_timeline.dart';
import '../../domain/entities/race_snapshot.dart';
import '../../logic/race_session_cubit.dart';
import '../../logic/race_session_state.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/ghost_panel.dart';
import '../widgets/race_feed_panel.dart';
import '../widgets/score_stage.dart';
import '../widgets/team_panel.dart';
import '../widgets/timeline_strip.dart';
import '../widgets/transport_bar.dart';

/// The race itself: both scoreboards, the clock, the ghost's activity and the
/// live feed.
class RaceScreen extends StatelessWidget {
  const RaceScreen({super.key, required this.session});

  final RaceSessionReady session;

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    final List<ContestProblem> problems = session.race.problems;
    final double maxPoints =
        problems.isEmpty ? 0 : problems.map((ContestProblem p) => p.maxPoints).reduce(math.max);

    final Map<String, int> ghostSolvedAt = <String, int>{
      for (final GhostEvent event in session.ghost.events) event.problemIndex: event.atSeconds,
    };
    final Map<String, int> teamSolvedAt = <String, int>{
      for (final TeamSolve solve in session.teamSolves) solve.problemIndex: solve.atSeconds,
    };

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppTopBar(
            live: session.running,
            statusLabel: session.running
                ? 'Live'
                : session.snapshot.finished
                    ? 'Final'
                    : 'Paused',
            context: Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    session.race.contest.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.bodyStrong.copyWith(fontSize: 12.5),
                  ),
                ),

              ],
            ),
            trailing: ActionButton(
              label: 'Change round',
              tone: ActionTone.quiet,
              dense: true,
              onPressed: cubit.backToSetup,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool wide = constraints.maxWidth >= 1120;
                  final Widget stage = ScoreStage(
                    snapshot: session.snapshot,
                    problems: problems,
                    ghostName: session.ghost.partyName,
                    ghostRank: session.ghost.partyRank,
                    ghostSolvedAt: ghostSolvedAt,
                    teamSolvedAt: teamSolvedAt,
                    teamLabel: session.teamLabel,
                  );
                  final Widget clock = Panel(
                    title: 'Race clock',
                    trailing: MicroLabel(
                      '${formatClock(session.elapsedSeconds)} elapsed · '
                      '${session.snapshot.finished ? 'final' : 'live'}',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TimelineStrip(
                          durationSeconds: session.race.contest.durationSeconds,
                          elapsedSeconds: session.elapsedSeconds,
                          ghostEvents: session.ghost
                              .eventsUpTo(session.elapsedSeconds),
                          teamSolves: session.teamSolves
                              .where((TeamSolve solve) =>
                                  solve.atSeconds <= session.elapsedSeconds)
                              .toList(),
                          maxPoints: maxPoints,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TransportBar(session: session),
                      ],
                    ),
                  );

                  if (!wide) {
                    return SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          SizedBox(height: 210, child: stage),
                          const SizedBox(height: AppSpacing.md),
                          clock,
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(height: 320, child: TeamPanel(session: session)),
                          const SizedBox(height: AppSpacing.md),
                          GhostPanel(session: session),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(height: 320, child: RaceFeedPanel(snapshot: session.snapshot)),
                        ],
                      ),
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          children: <Widget>[
                            SizedBox(height: 206, child: stage),
                            const SizedBox(height: AppSpacing.md),
                            clock,
                            const SizedBox(height: AppSpacing.md),
                            Expanded(child: TeamPanel(session: session)),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 336,
                        child: Column(
                          children: <Widget>[
                            GhostPanel(session: session),
                            const SizedBox(height: AppSpacing.md),
                            Expanded(child: RaceFeedPanel(snapshot: session.snapshot)),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
