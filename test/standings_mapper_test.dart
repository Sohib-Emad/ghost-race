import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_race/features/race/data/dto/standings_dto.dart';
import 'package:ghost_race/features/race/data/mappers/standings_mapper.dart';
import 'package:ghost_race/features/race/domain/entities/contest.dart';
import 'package:ghost_race/features/race/domain/entities/standing.dart';

Map<String, dynamic> payload() {
  return <String, dynamic>{
    'contest': <String, dynamic>{
      'id': 2294,
      'name': 'Codeforces Round 1139 (Div. 2)',
      'type': 'CF',
      'phase': 'FINISHED',
      'durationSeconds': 7200,
      'startTimeSeconds': 1796481300,
    },
    'problems': <Map<String, dynamic>>[
      <String, dynamic>{'index': 'A', 'name': 'Domino String'},
      <String, dynamic>{'index': 'B', 'name': 'Koshary II'},
    ],
    'rows': <Map<String, dynamic>>[
      <String, dynamic>{
        'party': <String, dynamic>{
          'participantId': 11,
          'members': <Map<String, dynamic>>[
            <String, dynamic>{'handle': 'cmh201068'},
          ],
        },
        'rank': 1,
        'points': 1000.0,
        'problemResults': <Map<String, dynamic>>[
          <String, dynamic>{'points': 500.0, 'rejectedAttemptCount': 0, 'bestSubmissionTimeSeconds': 108},
          <String, dynamic>{'points': 500.0, 'rejectedAttemptCount': 1, 'bestSubmissionTimeSeconds': 640},
        ],
      },
      <String, dynamic>{
        'party': <String, dynamic>{
          'participantId': 12,
          'teamName': 'nameless team',
          'members': <Map<String, dynamic>>[
            <String, dynamic>{'handle': 'a'},
            <String, dynamic>{'handle': 'b'},
          ],
        },
        'rank': 2,
        'points': 500.0,
        'problemResults': <Map<String, dynamic>>[
          <String, dynamic>{'points': 500.0, 'rejectedAttemptCount': 2, 'bestSubmissionTimeSeconds': 200},
          <String, dynamic>{'points': 0.0, 'rejectedAttemptCount': 3},
        ],
      },
    ],
  };
}

void main() {
  test('derives problem ceiling and solve count from the field', () {
    final ContestRace race = StandingsMapper.toRace(StandingsDto.fromJson(payload()));

    final ContestProblem a = race.problemByIndex('A');
    final ContestProblem b = race.problemByIndex('B');

    expect(a.maxPoints, 500);
    expect(a.solveCount, 2);
    expect(b.maxPoints, 500);
    expect(b.solveCount, 1);
    expect(race.hardestProblem.index, 'B');
    expect(race.difficultyRankOf('B'), 1);
    expect(race.difficultyRankOf('A'), 2);
    expect(race.totalParticipants, 2);
  });

  test('maps parties, team names and unsolved problems', () {
    final ContestRace race = StandingsMapper.toRace(StandingsDto.fromJson(payload()));

    final StandingRow first = race.standings.first;
    final StandingRow second = race.standings[1];

    expect(first.name, 'cmh201068');
    expect(first.solvedCount, 2);
    expect(second.name, 'nameless team');
    expect(second.isTeam, isTrue);
    expect(second.resultFor('B')?.solveSeconds, isNull);
    expect(second.rejectedCount, 5);
  });

  test('carries the contest through unchanged', () {
    final ContestRace race = StandingsMapper.toRace(StandingsDto.fromJson(payload()));

    expect(race.contest.id, 2294);
    expect(race.contest.durationSeconds, 7200);
    expect(race.contest.division, 'Div. 2');
  });
}
