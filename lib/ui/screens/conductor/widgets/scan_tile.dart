import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_style.dart';

class ScanTile extends StatelessWidget {
  const ScanTile({super.key, required this.scan});
  final Scan scan;

  @override
  Widget build(BuildContext context) {
    final style = ScanResultStyle.of(scan.result);
    final t = Theme.of(context).textTheme;
    return ListTile(
      leading: CircleAvatar(backgroundColor: style.soft, child: Icon(style.icon, color: style.color, size: 20)),
      title: Text(scan.ticketNumber ?? (scan.result == ScanResultKind.invalid ? 'Unrecognised code' : 'Ticket scan'),
          style: t.titleSmall),
      subtitle: Text(
        [
          if (scan.boarding != null) '${scan.boarding} → ${scan.destination ?? ''}',
          if (scan.totalPassengers != null) '${scan.totalPassengers} pax',
          scan.method == 'manual' ? 'manual' : 'QR',
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Fmt.time(scan.scannedAt), style: t.labelMedium),
          Text(scanShortLabel(scan.result), style: t.labelSmall?.copyWith(color: style.color)),
        ],
      ),
    );
  }
}

String scanShortLabel(ScanResultKind k) => switch (k) {
      ScanResultKind.valid => 'VALID',
      ScanResultKind.alreadyUsed => 'ALREADY USED',
      ScanResultKind.invalid => 'INVALID',
      ScanResultKind.expired => 'EXPIRED',
      ScanResultKind.wrongTrip => 'WRONG TRIP',
      ScanResultKind.cancelled => 'CANCELLED',
      ScanResultKind.notYetValid => 'NOT YET VALID',
    };
