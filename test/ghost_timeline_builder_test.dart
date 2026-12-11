import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_race/features/race/domain/entities/ghost_timeline.dart';
import 'package:ghost_race/features/race/domain/services/ghost_timeline_builder.dart';

import 'race_fixtures.dart';

void main() {
  const GhostTimelineBuilder builder = GhostTimelineBuilder();

  test('turns a real standings row into a clock-ordered timeline', () {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings.first);

    expect(ghost.events.length, 3);
    expect(ghost.events.map((GhostEvent e) => e.atSeconds).toList(), <int>[120, 900, 6400]);
    expect(ghost.totalPoints, 2000);
    expect(ghost.partyName, 'ghost_team');
  });

  test('scoreAt only counts solves that already happened', () {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings.first);

    expect(ghost.scoreAt(0), 0);
    expect(ghost.scoreAt(119), 0);
    expect(ghost.scoreAt(120), 500);
    expect(ghost.scoreAt(900), 1000);
    expect(ghost.scoreAt(7200), 2000);
  });

  test('finds the hardest problem by how few parties solved it', () {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings.first);

    expect(ghost.hardestProblemIndex, 'C');
  });

  test('marks a final-quarter attack on the hardest problem as resolved', () {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings.first);
    final AttackInfo? attack = ghost.attack;

    expect(attack, isNotNull);
    expect(attack!.problemIndex, 'C');
    expect(attack.resolved, isTrue);
    expect(attack.resolvedAtSeconds, 6400);
    expect(attack.inFinalQuarter, isTrue);
    expect(ghost.notes, isNotEmpty);
  });

  test('a party that never touched the hardest problem has no attack', () {
    final race = buildFixtureRace();
    final GhostTimeline ghost = builder.build(race: race, party: race.standings[2]);

    expect(ghost.attack, isNull);
    expect(ghost.notes.any((String note) => note.contains('Never opened C')), isTrue);
  });
}
