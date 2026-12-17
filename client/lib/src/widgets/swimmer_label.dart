import 'package:material_ui/material_ui.dart';

import '../domain/participants.dart';
import '../features/participants/participants_provider.dart';
import '../generated/tempo/v1/participant.pb.dart';
import '../theme/app_theme.dart';

/// "Adler, Anna" with birth year and club below.
class SwimmerLabel extends StatelessWidget {
  const SwimmerLabel(this.participant, this.roster, {super.key});

  final Participant participant;
  final Roster roster;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final club = roster.club(participant.clubId)?.name;
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(participantName(participant), overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
        // Year and club side by side, kept apart by space alone.
        Row(
          children: [
            Text('${participant.birthYear}', style: muted),
            if (club != null) ...[
              const SizedBox(width: Space.s + Space.xs),
              Flexible(child: Text(club, overflow: TextOverflow.ellipsis, style: muted)),
            ],
          ],
        ),
      ],
    );
  }
}
