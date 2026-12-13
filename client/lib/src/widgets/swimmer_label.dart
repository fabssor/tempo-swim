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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(participantName(participant), overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
        Text(
          ['${participant.birthYear}', ?club].join(' · '),
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures),
        ),
      ],
    );
  }
}
