import 'package:flutter/material.dart';

import '../../../../core/format/clock_format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/race_snapshot.dart';

/// Every solve from both sides, newest first. This is the live ticker.
class RaceFeedPanel extends StatelessWidget {
  const RaceFeedPanel({super.key, required this.snapshot});

  final RaceSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final List<RaceFeedItem> feed = snapshot.feed;
    return Panel(
      title: 'Race feed',
      expand: true,
      padding: EdgeInsets.zero,
      trailing: MicroLabel('${feed.length} events'),
      child: feed.isEmpty
          ? const StateNote(
              title: 'Nothing on the clock yet',
              body: 'Press play, or log your first solve.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: feed.length,
              itemBuilder: (BuildContext context, int index) {
                final RaceFeedItem item = feed[index];
                final bool isTeam = item.side == RaceSide.team;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 5),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 44,
                        child: Text(
                          formatClock(item.atSeconds),
                          style: AppType.numeric(10.5, color: AppPalette.textMuted, weight: FontWeight.w400),
                        ),
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        color: isTeam ? AppPalette.accent : AppPalette.ghost,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.body.copyWith(
                            fontSize: 12,
                            color: isTeam ? AppPalette.textPrimary : AppPalette.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '+${formatPoints(item.points)}',
                        style: AppType.numeric(
                          10.5,
                          color: isTeam ? AppPalette.accent : AppPalette.textMuted,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
