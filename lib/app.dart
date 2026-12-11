import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/deeplink/race_deep_link.dart';
import 'core/di/dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/race/logic/contest_catalog_cubit.dart';
import 'features/race/logic/race_session_cubit.dart';
import 'features/race/logic/race_session_state.dart';
import 'features/race/ui/screens/race_screen.dart';
import 'features/race/ui/screens/report_screen.dart';
import 'features/race/ui/screens/setup_screen.dart';

class GhostRaceApp extends StatelessWidget {
  const GhostRaceApp({super.key, required this.dependencies, this.deepLink});

  final AppDependencies dependencies;
  final RaceDeepLink? deepLink;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ghost Race',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ContestCatalogCubit>(
            create: (_) => ContestCatalogCubit(dependencies.raceRepository)..load(),
          ),
          BlocProvider<RaceSessionCubit>(
            create: (_) => RaceSessionCubit(repository: dependencies.raceRepository),
          ),
        ],
        child: AppShell(deepLink: deepLink),
      ),
    );
  }
}

/// Three screens, one source of truth: the session state decides which one.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.deepLink});

  final RaceDeepLink? deepLink;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    final RaceDeepLink? link = widget.deepLink;
    if (link == null || !link.opensRace) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RaceSessionCubit>().openFromLink(link);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RaceSessionCubit, RaceSessionState>(
      builder: (BuildContext context, RaceSessionState state) {
        final Widget screen;
        if (state is RaceSessionReady) {
          screen = state.showingReport && state.report != null
              ? ReportScreen(key: const ValueKey<String>('report'), report: state.report!)
              : RaceScreen(key: const ValueKey<String>('race'), session: state);
        } else {
          screen = SetupScreen(key: const ValueKey<String>('setup'), session: state);
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 160),
          child: screen,
        );
      },
    );
  }
}
