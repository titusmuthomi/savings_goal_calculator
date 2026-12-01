# savings_goal_calculator

Flutter Training Resource

Plan how long it takes to reach a savings target.

## Features

- Inputs: target, current savings, monthly contribution, optional annual interest (0-50 percent, compounded monthly) and optional deadline in months. All inputs are validated; errors replace the plan until fixed.
- Progress bar and percent saved, months to goal (also as years and months), estimated month, interest earned, and "not reachable within 100 years" when contributions are too low.
- With a deadline, shows the monthly contribution required to hit it.
- Line chart of projected balance with a dashed target line (drawn with a `CustomPainter`, no chart package).
- Save goals by name (saving the same name replaces it) in a persisted Goals tab; tap a goal to reopen it, delete goals.
- Light, dark or system theme, persisted.

## Structure

- `lib/main.dart` app root and theme state
- `lib/home_page.dart` tab shell and saved goals handling
- `lib/calculator_page.dart` inputs, results, save dialog
- `lib/goals_page.dart`, `lib/saved_goal.dart` saved goals
- `lib/goal.dart` projection maths, formatting, validators
- `lib/chart.dart` chart painter
- `lib/store.dart`, `lib/theme.dart` persistence and theming

Dependency: `shared_preferences`.

## Setup and run

This repo contains only Dart sources (`lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`). Platform folders (`android/`, `ios/`, `web/`, ...) are not included and are git-ignored. Generate them once, in the repo root:

```
flutter create .
flutter pub get
flutter run
```

Requires Flutter with Dart >= 3.3. Light and dark themes follow the system setting; the app bar button cycles system, light, dark and remembers the choice.

## Tests and analysis

```
flutter test
flutter analyze
```

Tests (`test/`): progress, months-to-goal with and without interest, projections, required monthly amount, formatting, validators, persistence, and widget tests for results, validation, deadline, interest, saving/reopening/deleting goals and theme.
