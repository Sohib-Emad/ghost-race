import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/contest.dart';
import '../../domain/entities/race_snapshot.dart';
import '../../domain/entities/team_member.dart';
import '../../logic/race_session_cubit.dart';
import '../../logic/race_session_state.dart';

/// Team mode: who is on what, and a one-tap way to put a solve on the clock
/// while the demo is running.
class TeamPanel extends StatelessWidget {
  const TeamPanel({super.key, required this.session});

  final RaceSessionReady session;

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    final List<ContestProblem> unsolved = session.race.problems
        .where((ContestProblem p) => !session.snapshot.teamSolved.contains(p.index))
        .toList();
    final List<TeamSolve> solves = List<TeamSolve>.of(session.teamSolves)
      ..sort((TeamSolve a, TeamSolve b) => a.atSeconds.compareTo(b.atSeconds));

    return Panel(
      title: session.manualTeam ? 'Your team · manual entry' : 'Your team · mirrored party',
      expand: true,
      padding: EdgeInsets.zero,
      trailing: session.snapshot.finished
          ? ActionButton(label: 'Report', dense: true, onPressed: cubit.openReport)
          : MicroLabel('${solves.length} solved'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: Column(
              children: <Widget>[
                for (final TeamMember member in session.members)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _MemberRow(member: member, unsolved: unsolved),
                  ),
              ],
            ),
          ),
          const Hairline(),
          Expanded(
            child: solves.isEmpty
                ? const StateNote(
                    title: 'No solves logged',
                    body: 'Assign a problem to a member, then hit Solved when they land it.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    itemCount: solves.length,
                    itemBuilder: (BuildContext context, int index) {
                      final TeamSolve solve = solves[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: 5,
                        ),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 46,
                              child: Text(
                                formatClock(solve.atSeconds),
                                style: AppType.numeric(10.5, color: AppPalette.textMuted, weight: FontWeight.w400),
                              ),
                            ),
                            Text(
                              solve.problemIndex,
                              style: AppType.numeric(12, color: AppPalette.accent, weight: FontWeight.w600),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                solve.memberName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.body.copyWith(fontSize: 12),
                              ),
                            ),
                            Text(
                              '+${formatPoints(solve.points)}',
                              style: AppType.numeric(10.5, color: AppPalette.textSecondary, weight: FontWeight.w400),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.unsolved});

  final TeamMember member;
  final List<ContestProblem> unsolved;

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    final String? selected =
        unsolved.any((ContestProblem p) => p.index == member.problemIndex) ? member.problemIndex : null;

    return Row(
      children: <Widget>[
        SizedBox(width: 148, child: _MemberNameField(member: member)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border.all(color: AppPalette.hairline),
              borderRadius: BorderRadius.circular(2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: selected,
                isExpanded: true,
                isDense: true,
                dropdownColor: AppPalette.surfaceRaised,
                borderRadius: BorderRadius.circular(3),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppPalette.textMuted),
                style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textPrimary),
                hint: Text('idle', style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textMuted)),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text('idle', style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textMuted)),
                  ),
                  for (final ContestProblem problem in unsolved)
                    DropdownMenuItem<String?>(
                      value: problem.index,
                      child: Text(
                        '${problem.index} · ${problem.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textPrimary),
                      ),
                    ),
                ],
                onChanged: (String? value) => cubit.assignProblem(member.id, value),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        ActionButton(
          label: 'Solved',
          dense: true,
          tone: member.problemIndex == null ? ActionTone.outline : ActionTone.primary,
          onPressed: member.problemIndex == null ? null : () => cubit.markSolved(member.problemIndex!),
        ),
      ],
    );
  }
}

class _MemberNameField extends StatefulWidget {
  const _MemberNameField({required this.member});

  final TeamMember member;

  @override
  State<_MemberNameField> createState() => _MemberNameFieldState();
}

class _MemberNameFieldState extends State<_MemberNameField> {
  late final TextEditingController _controller = TextEditingController(text: widget.member.name);

  @override
  void didUpdateWidget(covariant _MemberNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.member.name != oldWidget.member.name && _controller.text != widget.member.name) {
      _controller.text = widget.member.name;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    return TextField(
      controller: _controller,
      style: AppType.bodyStrong.copyWith(fontSize: 12.5),
      cursorWidth: 1,
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 9),
      ),
      onSubmitted: (String value) => cubit.renameMember(widget.member.id, value),
      onChanged: (String value) => cubit.renameMember(widget.member.id, value),
    );
  }
}
