import 'package:flutter/material.dart';

import 'app.dart';
import 'core/deeplink/race_deep_link.dart';
import 'core/di/dependencies.dart';

void main() {
  runApp(
    GhostRaceApp(
      dependencies: AppDependencies.production(),
      deepLink: RaceDeepLink.fromUri(Uri.base),
    ),
  );
}
