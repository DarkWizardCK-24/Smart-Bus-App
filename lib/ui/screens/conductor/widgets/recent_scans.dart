import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/providers/conductor_providers.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_tile.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

class RecentScans extends ConsumerWidget {
  const RecentScans({super.key, required this.fallback});
  final List<Scan> fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scans = ref.watch(recentScansProvider).value ?? fallback;
    if (scans.isEmpty) {
      return AppCard(child: Text('No scans yet today.', style: Theme.of(context).textTheme.bodyMedium));
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [for (final s in scans.take(8)) ScanTile(scan: s)]),
    );
  }
}
