import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/location_sharing.dart';
import 'package:smartbus/core/services/location_service.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// Live location sharing status for the in-progress trip.
class SharingPanel extends ConsumerWidget {
  const SharingPanel({super.key, required this.trip, required this.intervalSeconds});
  final Trip trip;
  final int intervalSeconds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(locationSharingProvider);
    final ctrl = ref.read(locationSharingProvider.notifier);
    final t = Theme.of(context).textTheme;
    final sharing = s.isSharing && s.tripId == trip.id;
    final (Color color, String title) = switch (s.phase) {
      SharingPhase.sharing when sharing => (AppColors.success, 'Sharing live location'),
      SharingPhase.starting => (AppColors.royal, 'Starting location sharing…'),
      SharingPhase.error => (AppColors.error, 'Location sharing stopped'),
      _ => (AppColors.textSecondary, 'Location sharing is off'),
    };
    return AppCard(
      border: Border.all(color: color.withValues(alpha: 0.35), width: 1.4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(sharing ? Icons.sensors_rounded : Icons.sensors_off_rounded, color: color),
          const SizedBox(width: Space.xs),
          Expanded(child: Text(title, style: t.titleSmall?.copyWith(color: color))),
          Switch(
            value: sharing || s.phase == SharingPhase.starting,
            onChanged: (v) => v ? ctrl.start(trip.id, intervalSeconds: intervalSeconds) : ctrl.stop(),
          ),
        ]),
        if (sharing)
          Text(
            s.lastSentAt == null
                ? (s.message ?? 'Getting your position…')
                : 'Last sent ${Fmt.time12(s.lastSentAt)}${s.message != null ? ' · ${s.message}' : ''}',
            style: t.bodySmall,
          ),
        if (s.phase == SharingPhase.error && s.message != null) ...[
          Text(s.message!, style: t.bodySmall?.copyWith(color: AppColors.error)),
          if (s.issue == LocationIssue.deniedForever || s.issue == LocationIssue.serviceOff)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => openLocationSettings(s.issue!),
                child: Text(s.issue == LocationIssue.serviceOff ? 'Turn on location' : 'Open settings'),
              ),
            ),
        ],
        const SizedBox(height: 4),
        Text(kIsWeb ? 'Keep this page open while driving: browsers stop sharing in the background.' : 'Sharing continues in the background while the trip runs. Closing SmartBus from recent apps stops it.',
            style: t.bodySmall?.copyWith(color: AppColors.textMuted)),
      ]),
    );
  }
}
