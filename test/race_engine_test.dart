import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_race/features/race/domain/entities/ghost_timeline.dart';
import 'package:ghost_race/features/race/domain/entities/race_snapshot.dart';
import 'package:ghost_race/features/race/domain/services/ghost_timeline_builder.dart';
import 'package:ghost_race/features/race/domain/services/race_engine.dart';

import 'race_fixtures.dart';

void main() {
  const GhostTimelineBuilder builder = GhostTimelineBuilder();

  RaceEngine engineWith(List<TeamSolve> solves) {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings.first);
    return RaceEngine(race: race, ghost: ghost, teamSolves: solves);
  }

  test('nothing has happened at second zero', () {
    final RaceSnapshot snapshot = engineWith(<TeamSolve>[]).snapshotAt(0);

    expect(snapshot.ghostScore, 0);
    expect(snapshot.teamScore, 0);
    expect(snapshot.feed, isEmpty);
    expect(snapshot.ghostSolved, isEmpty);
    expect(snapshot.nextGhostEvent?.problemIndex, 'A');
    expect(snapshot.secondsToNextGhostEvent, 120);
    expect(snapshot.inFinalQuarter, isFalse);
  });

  test('a logged solve only counts once the clock passes it', () {
    final List<TeamSolve> solves = <TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
    ];

    expect(engineWith(solves).snapshotAt(299).teamScore, 0);
    expect(engineWith(solves).snapshotAt(300).teamScore, 500);
    expect(engineWith(solves).snapshotAt(300).delta, 0);
  });

  test('the gap follows the clock, not the final result', () {
    final List<TeamSolve> solves = <TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
    ];

    expect(engineWith(solves).snapshotAt(200).delta, -500);
    expect(engineWith(solves).snapshotAt(400).delta, 0);
    expect(engineWith(solves).snapshotAt(1000).delta, -500);
  });

  test('the feed merges both sides newest first', () {
    final List<TeamSolve> solves = <TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
    ];
    final RaceSnapshot snapshot = engineWith(solves).snapshotAt(1000);

    expect(snapshot.feed.map((RaceFeedItem item) => item.atSeconds).toList(), <int>[900, 300, 120]);
    expect(snapshot.feed.first.side, RaceSide.ghost);
  });

  test('the ghost is shown pushing the hardest problem in the last quarter', () {
    final RaceSnapshot snapshot = engineWith(<TeamSolve>[]).snapshotAt(6000);

    expect(snapshot.inFinalQuarter, isTrue);
    expect(snapshot.ghostFocus?.problemIndex, 'C');
    expect(snapshot.ghostFocus?.isAttack, isTrue);
  });

  test('a finished race is clamped to the round duration', () {
    final RaceSnapshot snapshot = engineWith(<TeamSolve>[]).snapshotAt(99999);

    expect(snapshot.finished, isTrue);
    expect(snapshot.elapsedSeconds, 7200);
    expect(snapshot.progress, 1);
    expect(snapshot.ghostScore, 2000);
    expect(snapshot.leader, RaceSide.ghost);
  });
}
