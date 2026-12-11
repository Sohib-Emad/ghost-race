import 'package:flutter/material.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/contest.dart';
import '../../domain/entities/race_snapshot.dart';
import 'problem_chip.dart';

/// Ghost on the left, your team on the right, the gap in the middle. This is the
/// one block a viewer reads in a second.
class ScoreStage extends StatelessWidget {
  const ScoreStage({
    super.key,
    required this.snapshot,
    required this.problems,
    required this.ghostName,
    required this.ghostRank,
    required this.ghostSolvedAt,
    required this.teamSolvedAt,
    required this.teamLabel,
  });

  final RaceSnapshot snapshot;
  final List<ContestProblem> problems;
  final String ghostName;
  final int ghostRank;
  final Map<String, int> ghostSolvedAt;
  final Map<String, int> teamSolvedAt;
  final String teamLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: _SideCard(
            label: 'Ghost · rank #$ghostRank',
            name: ghostName,
            score: snapshot.ghostScore,
            solved: snapshot.ghostSolved,
            solvedAt: ghostSolvedAt,
            color: AppPalette.ghost,
            problems: problems,
            leading: snapshot.inFinalQuarter,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        _DeltaColumn(snapshot: snapshot),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _SideCard(
            label: 'Your team',
            name: teamLabel,
            score: snapshot.teamScore,
            solved: snapshot.teamSolved,
            solvedAt: teamSolvedAt,
            color: AppPalette.accent,
            problems: problems,
            accentLabel: true,
          ),
        ),
      ],
    );
  }
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.label,
    required this.name,
    required this.score,
    required this.solved,
    required this.solvedAt,
    required this.color,
    required this.problems,
    this.leading = false,
    this.accentLabel = false,
  });

  final String label;
  final String name;
  final double score;
  final List<String> solved;
  final Map<String, int> solvedAt;
  final Color color;
  final List<ContestProblem> problems;
  final bool leading;
  final bool accentLabel;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              MicroLabel(label, color: accentLabel ? AppPalette.accent : null),
              const Spacer(),
              if (leading)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(border: Border.all(color: AppPalette.accent), borderRadius: BorderRadius.circular(2)),
                  child: MicroLabel('Final quarter', color: AppPalette.accent),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppType.title),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(formatPoints(score), style: AppType.numeric(34, color: color, weight: FontWeight.w600)),
              const SizedBox(width: 6),
              MicroLabel('pts'),
              const Spacer(),
              Text(
                '${solved.length}/${problems.length} solved',
                style: AppType.numeric(11.5, color: AppPalette.textSecondary, weight: FontWeight.w400),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final ContestProblem problem in problems)
                ProblemChip(
                  index: problem.index,
                  solved: solved.contains(problem.index),
                  color: color,
                  solveSeconds: solvedAt[problem.index],
                  points: problem.maxPoints,
                  tooltip: '${problem.index} · ${problem.name} · '
                      '${problem.solveCount} of the field solved it',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeltaColumn extends StatelessWidget {
  const _DeltaColumn({required this.snapshot});

  final RaceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final bool ahead = snapshot.delta > 0;
    final bool level = snapshot.delta == 0;
    final String label = level ? 'Level' : (ahead ? 'You lead' : 'Ghost leads');
    final Color color = level
        ? AppPalette.textSecondary
        : (ahead ? AppPalette.accent : AppPalette.textPrimary);

    return SizedBox(
      width: 116,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          MicroLabel(label),
          const SizedBox(height: AppSpacing.sm),
          Text(
            level ? '0' : formatSignedPoints(snapshot.delta),
            style: AppType.numeric(22, color: color, weight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          MicroLabel('pts'),
          const SizedBox(height: AppSpacing.md),
          Container(
            height: 1,
            width: 28,
            color: level ? AppPalette.hairline : color.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSpacing.sm),
          MicroLabel(snapshot.inFinalQuarter ? 'Final quarter' : 'Q${_quarter(snapshot.progress)} of 4'),
        ],
      ),
    );
  }

  int _quarter(double progress) {
    final int q = (progress * 4).floor() + 1;
    return q.clamp(1, 4);
  }
}
