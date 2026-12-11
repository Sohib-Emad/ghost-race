# Ghost Race

Race a real Codeforces team. Not a simulation of one: the ghost is a party that
actually competed in a finished round, replayed second by second from the
timestamps Codeforces recorded.

Two scoreboards, one clock, a live feed of every solve from both sides. In the
last quarter the ghost turns to the hardest problem of the round, which is
exactly when the race usually gets decided.

## How it works

1. `contest.standings` already carries, per problem, the score earned, the
   rejected attempts and the second the accepted submission landed. That is a
   complete race timeline; nothing is simulated.
2. A pure race engine maps an elapsed second to both scores, both solved sets,
   what the ghost is working on, the next solve and its countdown, and the merged
   feed. No I/O, no Flutter, no timers, so it is fully unit tested.
3. Difficulty comes from the field itself: the problem the fewest parties solved
   is the hardest. The ghost's push on it is what the last quarter shows.

## Stack

Flutter, one codebase. Built for web tonight because a browser is the fastest
convincing demo and nothing has to be installed on a judge's laptop; the same
code compiles to Android later. The domain layer is plain Dart with no Flutter
imports.

## Architecture

Clean architecture, dependencies pointing inwards:

```
lib/core/        di, Codeforces transport, theme, shared widgets, formatting
lib/features/race/
  domain/        entities, services (GhostTimelineBuilder, RaceEngine,
                 RaceReportBuilder), RaceRepository interface. Pure Dart.
  data/          DTOs, mappers, CodeforcesRaceRepository (caching).
  logic/         Cubits and states: the only mutable state.
  ui/            Screens and widgets. No business logic.
test/            Domain and mapper unit tests.
```

- The UI never computes a score; it renders a `RaceSnapshot` the engine built.
- The repository is an interface in `domain/`, implemented in `data/`.
- Numbers that tick are monospace with tabular figures so they do not jitter.

## Data notes

Public Codeforces API, no key. Non-gym standings are served only to anonymous
calls with `contestId` alone; a Div. 2 payload is 4-6 MB (about 5,800 parties),
parsed once and cached. Scoring scales differ by contest type and are shown as
the API reports them; hacks are not modelled.

## Run

```bash
flutter pub get
flutter run -d chrome
flutter build web --release
flutter test
```
