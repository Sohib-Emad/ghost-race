import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/race_report.dart';
import '../../logic/race_session_cubit.dart';
import '../widgets/app_top_bar.dart';

/// After the clock stops: the verdict, the numbers that explain it, and where
/// the time actually went, problem by problem.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.report});

  final RaceReport report;

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    final int maxSeconds = <int>[
      for (final ProblemBreakdown problem in report.problems) ...<int>[
        problem.ghostSeconds ?? 0,
        problem.teamSeconds ?? 0,
      ],
    ].fold<int>(1, math.max);

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppTopBar(
            context: Text(
              'After-action report',
              style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textSecondary),
            ),
            trailing: ActionButton(
              label: 'Back to the race',
              tone: ActionTone.quiet,
              dense: true,
              onPressed: cubit.closeReport,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _Header(report: report),
                      const SizedBox(height: AppSpacing.xl),
                      _Stats(report: report),
                      const SizedBox(height: AppSpacing.md),
                      Panel(
                        title: 'Where the time went',
                        trailing: MicroLabel('ghost above, you below'),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          AppSpacing.lg,
                        ),
                        child: Column(
                          children: <Widget>[
                            for (final ProblemBreakdown problem in report.problems)
                              _ProblemRow(problem: problem, maxSeconds: maxSeconds),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Panel(
                        title: 'Findings',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            for (final String finding in report.findings)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      margin: const EdgeInsets.only(top: 6, right: AppSpacing.sm),
                                      width: 3,
                                      height: 3,
                                      color: AppPalette.accent,
                                    ),
                                    Expanded(
                                      child: Text(
                                        finding,
                                        style: AppType.body.copyWith(color: AppPalette.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.report});

  final RaceReport report;

  @override
  Widget build(BuildContext context) {
    final bool ahead = report.delta > 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MicroLabel(report.contestName),
              const SizedBox(height: AppSpacing.sm),
              Text(
                report.verdict,
                style: AppType.headline.copyWith(
                  fontSize: 26,
                  color: ahead ? AppPalette.accent : AppPalette.textPrimary,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${formatPoints(report.teamScore)} vs ${formatPoints(report.ghostScore)} points · '
                '${report.teamSolves} vs ${report.ghostSolves} solves · '
                '${formatClock(report.durationSeconds)} round',
                style: AppType.numeric(11.5, color: AppPalette.textMuted, weight: FontWeight.w400),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
        ActionButton(
          label: 'New race',
          icon: Icons.replay_rounded,
          tone: ActionTone.outline,
          onPressed: context.read<RaceSessionCubit>().backToSetup,
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.report});

  final RaceReport report;

  @override
  Widget build(BuildContext context) {
    final List<Widget> blocks = <Widget>[
      _Stat(label: 'Your points', value: formatPoints(report.teamScore), accent: true),
      _Stat(label: 'Ghost points', value: formatPoints(report.ghostScore)),
      _Stat(
        label: 'First solve',
        value: report.teamFirstSolveSeconds == null ? '—' : formatClock(report.teamFirstSolveSeconds!),
        sub: report.ghostFirstSolveSeconds == null
            ? null
            : 'ghost ${formatClock(report.ghostFirstSolveSeconds!)}',
      ),
      _Stat(
        label: 'Longest gap',
        value: report.longestGapSeconds == null ? '—' : formatClock(report.longestGapSeconds!),
        sub: report.longestGapProblem == null ? null : 'before ${report.longestGapProblem}',
      ),
      _Stat(
        label: 'Idle between solves',
        value: formatClock(report.teamIdleSeconds),
        sub: 'total gaps, first solve excluded',
      ),
      _Stat(
        label: 'Problems left',
        value: '${report.problems.where((ProblemBreakdown p) => p.teamSeconds == null).length}',
        sub: 'of ${report.problems.length}',
      ),
    ];

    return Panel(
      padding: EdgeInsets.zero,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < blocks.length; i++) ...<Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: blocks[i],
              ),
            ),
            if (i != blocks.length - 1) const SizedBox(height: 56, child: Hairline(vertical: true)),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.sub, this.accent = false});

  final String label;
  final String value;
  final String? sub;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        MicroLabel(label),
        const SizedBox(height: AppSpacing.sm),
        Text(
          value,
          style: AppType.numeric(
            20,
            color: accent ? AppPalette.accent : AppPalette.textPrimary,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          sub ?? '',
          style: AppType.body.copyWith(fontSize: 10.5, color: AppPalette.textMuted, height: 1.2),
        ),
      ],
    );
  }
}

class _ProblemRow extends StatelessWidget {
  const _ProblemRow({required this.problem, required this.maxSeconds});

  final ProblemBreakdown problem;
  final int maxSeconds;

  @override
  Widget build(BuildContext context) {
    final double ghostFactor = (problem.ghostSeconds ?? 0) / maxSeconds;
    final double teamFactor = (problem.teamSeconds ?? 0) / maxSeconds;
    final int? gap = problem.gapSeconds;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 26,
            child: Text(
              problem.index,
              style: AppType.numeric(13, color: AppPalette.textPrimary, weight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 210,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  problem.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.bodyStrong.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 2),
                MicroLabel(
                  'difficulty #${problem.difficultyRank} · ${formatPoints(problem.pointsPossible)} pts',
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              children: <Widget>[
                _Bar(factor: ghostFactor, color: AppPalette.ghost, seconds: problem.ghostSeconds),
                const SizedBox(height: 4),
                _Bar(factor: teamFactor, color: AppPalette.accent, seconds: problem.teamSeconds),
              ],
            ),
          ),
          SizedBox(
            width: 96,
            child: Text(
              gap == null
                  ? (problem.ghostSeconds == null && problem.teamSeconds == null ? 'both skipped' : '—')
                  : (gap > 0 ? '+${formatClock(gap)}' : (gap < 0 ? '-${formatClock(-gap)}' : 'level')),
              textAlign: TextAlign.right,
              style: AppType.numeric(
                10.5,
                color: gap != null && gap > 0 ? AppPalette.textSecondary : AppPalette.textMuted,
                weight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.factor, required this.color, required this.seconds});

  final double factor;
  final Color color;
  final int? seconds;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Stack(
            children: <Widget>[
              Container(height: 6, color: AppPalette.surfaceRaised),
              FractionallySizedBox(
                widthFactor: factor.clamp(0.0, 1.0),
                child: Container(height: 6, color: color),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 46,
          child: Text(
            seconds == null ? '—' : formatClock(seconds!),
            textAlign: TextAlign.right,
            style: AppType.numeric(10.5, color: AppPalette.textMuted, weight: FontWeight.w400),
          ),
        ),
      ],
    );
  }
}
