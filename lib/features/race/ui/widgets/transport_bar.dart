import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../logic/race_session_cubit.dart';
import '../../logic/race_session_state.dart';

/// Play, pause, restart, speed and scrub. The clock is the product here, so it
/// gets real controls rather than a fake progress bar.
class TransportBar extends StatelessWidget {
  const TransportBar({super.key, required this.session});

  final RaceSessionReady session;

  @override
  Widget build(BuildContext context) {
    final RaceSessionCubit cubit = context.read<RaceSessionCubit>();
    final int duration = session.race.contest.durationSeconds;
    final List<String> speedLabels = <String>['1x', '4x', '16x', '60x'];
    final String selectedSpeed =
        '${session.speed.toStringAsFixed(session.speed == session.speed.roundToDouble() ? 0 : 1)}x';

    return Row(
      children: <Widget>[
        ActionButton(
          label: session.running
              ? 'Pause'
              : session.snapshot.finished
                  ? 'Replay'
                  : 'Resume',
          icon: session.running ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: cubit.toggleRunning,
        ),
        const SizedBox(width: AppSpacing.sm),
        ActionButton(
          label: 'Restart',
          tone: ActionTone.outline,
          icon: Icons.replay_rounded,
          onPressed: cubit.restart,
        ),
        const SizedBox(width: AppSpacing.lg),
        Segmented(
          options: speedLabels,
          selected: speedLabels.contains(selectedSpeed) ? selectedSpeed : '16x',
          onSelected: (String label) {
            final int index = speedLabels.indexOf(label);
            if (index >= 0) cubit.setSpeed(RaceSessionCubit.speeds[index]);
          },
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 4),
            ),
            child: Slider(
              value: session.elapsedSeconds.toDouble().clamp(0, duration.toDouble()),
              max: duration.toDouble(),
              onChanged: (double value) => cubit.seekTo(value.round()),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          '${formatClock(session.elapsedSeconds)} / ${formatClock(duration)}',
          style: AppType.numeric(12, color: AppPalette.textSecondary, weight: FontWeight.w400),
        ),
      ],
    );
  }
}
