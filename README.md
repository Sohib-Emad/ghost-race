# Ghost Race

Race a real Codeforces team. Not a simulation of one: the ghost is a party that
actually competed in a finished round, replayed second by second from the
timestamps Codeforces recorded.

The screen you demo: two scoreboards, one clock, and a live feed of every solve
from both sides. When the last quarter starts, the ghost turns to the hardest
problem of the round, which is exactly when the race usually gets decided.

## The idea

Practice is lonely. You solve an old contest alone, you have no idea whether
your pace is good, and the editorial tells you the answer before you have the
feeling of a race.

Ghost Race fixes that: pick a finished round, pick a party that competed in it,
and race their timeline. The ghost's solves land on your clock when they landed
in the real contest. You are ahead at minute 40 or you are not, and you can see
exactly which problem cost you the round.

Three pieces make it work:

1. **The ghost timeline.** A party's standings row already contains, per problem,
   the score earned, the number of rejected attempts, and the second the accepted
   submission landed. That is a complete race timeline; no simulation needed.
2. **The race engine.** A pure function of the clock. Give it an elapsed second,
   it returns both scores, both solved sets, what the ghost is working on, the
   next solve and its countdown, and the merged feed. No I/O, no Flutter, no
   timers, so it is fully unit tested.
3. **The attack.** Difficulty is derived from the field itself: the problem the
   fewest parties solved is the hardest one. In the last quarter the ghost is
   shown pushing it, with its rejected attempts and, if it cracked it, the exact
   second it did.

## What runs today

- **Setup**: the 60 most recent finished rounds, live from the Codeforces API.
  Pick a round, then the ghost from its real standings (top 80 parties, rank and
  score shown), then your side: manual entry, or mirror another party so the race
  plays out on its own.
- **Race**: both scoreboards with per-problem chips, the points gap, the round on
  one axis with the ghost's solves above the line and yours below, transport
  controls (pause, restart, 1x/4x/16x/60x, scrub), the ghost's current problem and
  next solve, and a live feed of every solve from both sides.
- **Team mode**: three member slots, each with the problem they are on; log a
  solve with one tap at the current clock time.
- **Report**: verdict, points and solves, first solve against the ghost's first
  solve, longest stretch without a solve, and a per-problem breakdown with both
  sides' times and the gap.
- **Deep links**, so a demo can jump straight to the tense part:
  `/?contest=2294&ghost=251643287&mirror=251673468&t=4200`, and `&report=1` for
  the after-action report.

## Why Flutter

The event accepts web or mobile, the demo is a screen other people watch, and the
author of this repo builds Flutter. So: one Flutter codebase, built for web
tonight because a browser is the fastest convincing screen and nothing has to be
installed on a judge's laptop, and the same code compiles to Android later
without a rewrite. The domain layer is plain Dart with no Flutter imports, so it
moves to any target untouched.

## Architecture

Clean architecture, one feature, dependencies pointing inwards.

```
lib/
  core/                        # shared, framework-level
    di/                        # composition root (manual, one place)
    network/                   # Codeforces transport + ApiFailure
    theme/                     # palette, spacing scale, type scale, ThemeData
    widgets/                   # Panel, ActionButton, Segmented, StateNote...
    format/                    # clock, points, date formatting
    deeplink/                  # ?contest=... parsing
  features/race/
    domain/                    # pure Dart, no Flutter, no HTTP
      entities/                # Contest, ContestProblem, ContestRace, StandingRow,
                               # SolveRecord, GhostTimeline, GhostEvent, AttackInfo,
                               # RaceSnapshot, TeamSolve, TeamMember, RaceReport
      services/                # GhostTimelineBuilder, RaceEngine, RaceReportBuilder
      repositories/            # RaceRepository (interface only)
    data/                      # the outside world
      dto/                     # Codeforces JSON, defensive parsing
      mappers/                 # DTO -> domain, derives difficulty and ceilings
      repositories/            # CodeforcesRaceRepository (caching, rate-limit aware)
    logic/                     # Cubits + states, the only mutable state
    ui/                        # screens + widgets, no business logic
test/                          # domain + mapper unit tests
```

Rules the code keeps:

- The UI never computes a score. It renders `RaceSnapshot`, which the engine built.
- The domain never sees JSON, Dio or a widget. `ContestRace` is already derived.
- The repository is an interface in `domain/`, implemented in `data/`, so tests use
  fixtures and an offline build can swap in a cache.
- Everything that ticks is a monospace, tabular figure, so numbers do not jitter
  while the clock runs.

## Data source

Public Codeforces API, no key, no auth.

- `contest.list?gym=false` for the catalogue, filtered to finished rounds between
  30 minutes and 5 hours (that drops week-long practice contests), newest first.
- `contest.standings?contestId=<id>` for a round. Non-gym standings are served
  only to anonymous calls with `contestId` alone, so the app sends nothing else.
  The payload is 4-6 MB on a Div. 2 round (about 5,800 parties), so it is parsed
  once and cached per session; standings of a finished round never change.
- Problem ceilings and difficulty are derived from that one payload instead of
  spending a second call on `problemset.problems`: the ceiling is the best score
  any party earned, difficulty is how few parties solved it.

Two honest notes about the data:

- Scoring scales differ between contest types. A Div. 2 round has decaying points
  (498 for an early A, 1,595 for a late F, winner around 8,000). Team-style
  rounds score 1 per problem. The app shows whatever the API reports and never
  rescales it.
- Hacks are not modelled. The ghost's timeline is accepted submissions only.

## Design system

One accent, one neutral ramp, one spacing scale, no gradients.

- Palette: `#0A0B0D` page, `#0F1114` panel, `#22262D` hairline, `#ECEEF2` text,
  `#FF6A2B` accent (your side), `#B3BBC7` ghost.
- Spacing: 2/4/8/12/16/24/32, used everywhere, no ad-hoc padding.
- Type: the platform stack, no bundled fonts, so a fresh clone builds with zero
  asset dependencies. Numerals use tabular figures so a ticking clock does not
  jitter. Micro labels are 10px, uppercase, 1.4 tracking.
- Components: `Panel`, `ActionButton` (primary/outline/quiet), `Segmented`,
  `ProblemChip`, `StateNote`, `LoadingBars`, `StatusDot`.
- Real states everywhere: loading, empty, error with retry, live, final.

## Run it

```bash
flutter pub get
flutter run -d chrome          # dev
flutter build web --release    # the demo build
flutter test                   # 18 domain and mapper tests
flutter analyze                # clean
```

## Next for the team

- Read a team's own submissions live during a contest (`contest.status`), not just
  finished rounds, so the ghost can race you in real time.
- Score hacks and penalties, and let the ghost's `rejectedAttemptCount` drive a
  "ghost is stuck" state on the timeline.
- Persist a race (SQLite) and share a result card.
- Auth + a real backend if teams want shared rooms; the repository interface is
  where that lands, nothing above it changes.
