import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/contest.dart';
import '../../domain/entities/standing.dart';
import '../../logic/contest_catalog_cubit.dart';
import '../../logic/contest_catalog_state.dart';
import '../../logic/race_session_cubit.dart';
import '../../logic/race_session_state.dart';
import '../widgets/app_top_bar.dart';

/// Setup: pick a finished round, then the party whose race you want to run
/// against. Everything on the right is real standings data.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.session});

  final RaceSessionState session;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const int _candidateLimit = 80;
  static const int _defaultGhostSlot = 5;

  String _query = '';
  int? _ghostId;
  int? _mirrorId;
  bool _manual = true;
  int? _selectionContestId;

  ContestRace? get _race {
    final RaceSessionState session = widget.session;
    if (session is RaceSessionLoaded) return session.race;
    if (session is RaceSessionReady) return session.race;
    return null;
  }

  @override
  void didUpdateWidget(covariant SetupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ContestRace? race = _race;
    if (race != null && race.contest.id != _selectionContestId) {
      _selectionContestId = race.contest.id;
      _ghostId = null;
      _mirrorId = null;
      _manual = true;
    }
  }

  int? _defaultGhostId(ContestRace? race) {
    if (race == null) return null;
    final List<StandingRow> candidates = race.ghostCandidates;
    if (candidates.isEmpty) return null;
    final int index = candidates.length > _defaultGhostSlot ? _defaultGhostSlot : 0;
    return candidates[index].participantId;
  }

  @override
  Widget build(BuildContext context) {
    final ContestRace? race = _race;
    final int? ghostId = _ghostId ?? _defaultGhostId(race);

    return Scaffold(
      body: Column(
        children: <Widget>[
          AppTopBar(
            context: Text(
              'Race a real team from a finished round',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.body.copyWith(fontSize: 12, color: AppPalette.textSecondary),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(width: 320, child: _buildContestColumn(race)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _buildGhostColumn(race, ghostId)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: _buildSideColumn(race)),
                ],
              ),
            ),
          ),
          _buildFooter(race, ghostId),
        ],
      ),
    );
  }

  Widget _buildContestColumn(ContestRace? race) {
    return Panel(
      title: 'Contest',
      expand: true,
      padding: EdgeInsets.zero,
      child: BlocBuilder<ContestCatalogCubit, ContestCatalogState>(
        builder: (BuildContext context, ContestCatalogState state) {
          if (state is ContestCatalogLoading) {
            return const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingBars(rows: 10));
          }
          if (state is ContestCatalogFailure) {
            return StateNote(
              title: 'Contest list unavailable',
              body: state.message,
              action: ActionButton(
                label: 'Retry',
                tone: ActionTone.outline,
                onPressed: () => context.read<ContestCatalogCubit>().load(),
              ),
            );
          }
          if (state is! ContestCatalogReady) return const SizedBox.shrink();

          final List<Contest> contests = state.contests
              .where((Contest c) => c.name.toLowerCase().contains(_query.toLowerCase()))
              .toList();

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                child: TextField(
                  style: AppType.body.copyWith(fontSize: 12.5, color: AppPalette.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Filter rounds',
                    prefixIcon: Icon(Icons.search_rounded, size: 16, color: AppPalette.textMuted),
                    prefixIconConstraints: BoxConstraints(minWidth: 34, minHeight: 20),
                  ),
                  onChanged: (String value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: contests.isEmpty
                    ? const StateNote(title: 'No round matches that filter')
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        itemCount: contests.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Contest contest = contests[index];
                          final bool selected = race?.contest.id == contest.id;
                          return _ContestTile(
                            contest: contest,
                            selected: selected,
                            onTap: () => context.read<RaceSessionCubit>().loadContest(contest.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGhostColumn(ContestRace? race, int? ghostId) {
    final RaceSessionState session = widget.session;

    return Panel(
      title: 'Ghost',
      expand: true,
      padding: EdgeInsets.zero,
      trailing: race == null ? null : MicroLabel('${race.totalParticipants} parties'),
      child: () {
        if (session is RaceSessionLoading) {
          return const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingBars(rows: 8));
        }
        if (session is RaceSessionFailure) {
          return StateNote(
            title: 'Could not load that contest',
            body: session.message,
            action: ActionButton(
              label: 'Retry',
              tone: ActionTone.outline,
              onPressed: () {
                final int? id = session.contestId;
                if (id != null) context.read<RaceSessionCubit>().loadContest(id);
              },
            ),
          );
        }
        if (race == null) {
          return const StateNote(
            title: 'Pick a round first',
            body: 'The ghost is a party that actually competed in that round.',
          );
        }
        return _PartyList(
          race: race,
          selectedId: ghostId,
          onSelect: (int id) => setState(() => _ghostId = id),
          emptyNote: 'No parties in this round.',
        );
      }(),
    );
  }

  Widget _buildSideColumn(ContestRace? race) {
    if (race == null) {
      return const Panel(
        title: 'Your side',
        expand: true,
        child: StateNote(
          title: 'Manual entry or a real party',
          body: 'Log your solves live, or mirror another party to see the race play out on its own.',
        ),
      );
    }

    return Panel(
      title: 'Your side',
      expand: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _ManualTile(
            selected: _manual,
            onTap: () => setState(() {
              _manual = true;
              _mirrorId = null;
            }),
          ),
          const Hairline(),
          Expanded(
            child: _PartyList(
              race: race,
              selectedId: _manual ? null : _mirrorId,
              onSelect: (int id) => setState(() {
                _manual = false;
                _mirrorId = id;
              }),
              emptyNote: 'No parties in this round.',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(ContestRace? race, int? ghostId) {
    final bool ready = race != null && ghostId != null;
    final StandingRow? ghost = ready ? race.rowByParticipant(ghostId) : null;
    final StandingRow? mirror = (!_manual && _mirrorId != null && race != null)
        ? race.rowByParticipant(_mirrorId!)
        : null;

    final String summary = race == null
        ? 'Pick a contest to load its real standings.'
        : '${race.contest.name} · ${race.problems.length} problems · ghost: '
            '${ghost?.name ?? 'none selected'} · your side: ${mirror?.name ?? 'manual entry'}';

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppPalette.hairline)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.body.copyWith(fontSize: 12),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          ActionButton(
            label: 'Start race',
            icon: Icons.play_arrow_rounded,
            onPressed: ready
                ? () => context.read<RaceSessionCubit>().startRace(
                      ghostId: ghostId,
                      mirrorId: _manual ? null : _mirrorId,
                    )
                : null,
          ),
        ],
      ),
    );
  }
}

class _ContestTile extends StatefulWidget {
  const _ContestTile({required this.contest, required this.selected, required this.onTap});

  final Contest contest;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ContestTile> createState() => _ContestTileState();
}

class _ContestTileState extends State<_ContestTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppPalette.surfaceRaised
                : (_hover ? const Color(0x08FFFFFF) : Colors.transparent),
            border: Border(
              left: BorderSide(
                color: widget.selected ? AppPalette.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                widget.contest.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.bodyStrong.copyWith(
                  color: widget.selected ? AppPalette.textPrimary : AppPalette.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${formatShortDate(widget.contest.startTime)} · '
                '${widget.contest.durationSeconds ~/ 60} min · #${widget.contest.id}',
                style: AppType.numeric(10.5, color: AppPalette.textMuted, weight: FontWeight.w400),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartyList extends StatelessWidget {
  const _PartyList({
    required this.race,
    required this.selectedId,
    required this.onSelect,
    required this.emptyNote,
  });

  final ContestRace race;
  final int? selectedId;
  final ValueChanged<int> onSelect;
  final String emptyNote;

  @override
  Widget build(BuildContext context) {
    final List<StandingRow> parties =
        race.ghostCandidates.take(_SetupScreenState._candidateLimit).toList();
    if (parties.isEmpty) return StateNote(title: emptyNote);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      itemCount: parties.length,
      itemBuilder: (BuildContext context, int index) {
        final StandingRow party = parties[index];
        return _PartyTile(
          party: party,
          problemCount: race.problems.length,
          selected: party.participantId == selectedId,
          onTap: () => onSelect(party.participantId),
        );
      },
    );
  }
}

class _PartyTile extends StatefulWidget {
  const _PartyTile({
    required this.party,
    required this.problemCount,
    required this.selected,
    required this.onTap,
  });

  final StandingRow party;
  final int problemCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PartyTile> createState() => _PartyTileState();
}

class _PartyTileState extends State<_PartyTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppPalette.surfaceRaised
                : (_hover ? const Color(0x08FFFFFF) : Colors.transparent),
            border: Border(
              left: BorderSide(
                color: widget.selected ? AppPalette.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 34,
                child: Text(
                  '#${widget.party.rank}',
                  style: AppType.numeric(
                    10.5,
                    color: widget.selected ? AppPalette.accent : AppPalette.textMuted,
                    weight: FontWeight.w400,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  widget.party.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body.copyWith(
                    fontSize: 12.5,
                    color: widget.selected ? AppPalette.textPrimary : AppPalette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${widget.party.solvedCount}/${widget.problemCount}',
                style: AppType.numeric(10.5, color: AppPalette.textMuted, weight: FontWeight.w400),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                formatPoints(widget.party.points),
                style: AppType.numeric(
                  10.5,
                  color: widget.selected ? AppPalette.textSecondary : AppPalette.textMuted,
                  weight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualTile extends StatelessWidget {
  const _ManualTile({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? AppPalette.surfaceRaised : Colors.transparent,
          border: Border(
            left: BorderSide(color: selected ? AppPalette.accent : Colors.transparent, width: 2),
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.keyboard_alt_outlined,
              size: 14,
              color: selected ? AppPalette.accent : AppPalette.textMuted,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Manual entry',
                style: AppType.bodyStrong.copyWith(
                  color: selected ? AppPalette.textPrimary : AppPalette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
