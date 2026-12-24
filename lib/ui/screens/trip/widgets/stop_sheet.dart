import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/info_row.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

enum StopAction { board, alight }

/// Details for a tapped stop with "Board here" / "Get off here".
Future<StopAction?> showStopSheet(
  BuildContext context, {
  required RouteStop stop,
  required int totalStops,
  required bool canBoard,
  required bool canAlight,
  required bool selectable,
  String? alightHint,
}) {
  return showModalBottomSheet<StopAction>(
    context: context,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
    builder: (context) {
      final t = Theme.of(context).textTheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.softBlue,
                child: Text('${stop.sequence}', style: t.titleSmall?.copyWith(color: AppColors.navy)),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(stop.stop.name, style: t.titleLarge),
                  Text('${stop.stop.city} · stop ${stop.sequence} of $totalStops', style: t.bodySmall),
                ]),
              ),
            ]),
            const SizedBox(height: Space.md),
            InfoRow('Scheduled arrival', Fmt.time12(stop.scheduledArrival)),
            InfoRow('Scheduled departure', Fmt.time12(stop.scheduledDeparture)),
            InfoRow('Distance from origin', Fmt.distance(stop.distanceM)),
            const SizedBox(height: Space.xs),
            Wrap(spacing: Space.xs, children: [
              StatusPill(stop.boardingAllowed ? 'Boarding allowed' : 'No boarding',
                  dense: true, tone: stop.boardingAllowed ? PillTone.success : PillTone.neutral),
              StatusPill(stop.alightingAllowed ? 'Drop-off allowed' : 'No drop-off',
                  dense: true, tone: stop.alightingAllowed ? PillTone.success : PillTone.neutral),
            ]),
            if (selectable) ...[
              const SizedBox(height: Space.lg),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: canBoard ? () => Navigator.pop(context, StopAction.board) : null,
                    icon: const Icon(Icons.login_rounded),
                    label: const Text('Board here'),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canAlight ? () => Navigator.pop(context, StopAction.alight) : null,
                    icon: const Icon(Icons.flag_rounded),
                    label: const Text('Get off here'),
                  ),
                ),
              ]),
              if (!canAlight && alightHint != null) ...[
                const SizedBox(height: Space.xs),
                Text(alightHint, style: t.bodySmall, textAlign: TextAlign.center),
              ],
            ],
          ],
        ),
      );
    },
  );
}
