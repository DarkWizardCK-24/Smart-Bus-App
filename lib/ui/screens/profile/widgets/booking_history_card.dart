import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/screens/profile/widgets/booking_tile.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// The ten most recent bookings.
class BookingHistoryCard extends ConsumerWidget {
  const BookingHistoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(myBookingsProvider).when(
        loading: () => const Padding(
          padding: EdgeInsets.all(Space.md),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => AppCard(
          child: Row(children: [
            Expanded(child: Text(ApiException.from(e).message)),
            TextButton(onPressed: () => ref.invalidate(myBookingsProvider), child: const Text('Retry')),
          ]),
        ),
        data: (list) => list.isEmpty
            ? AppCard(child: Text('No bookings yet.', style: Theme.of(context).textTheme.bodyMedium))
            : AppCard(
                padding: EdgeInsets.zero,
                child: Column(children: [for (final b in list.take(10)) BookingTile(b)]),
              ),
      );
}
