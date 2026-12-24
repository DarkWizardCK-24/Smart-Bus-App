import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/section_header.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';
import 'package:smartbus/ui/widgets/ticket_preview_card.dart';

/// Upcoming ticket (first of `/tickets/my?status=upcoming`).
class UpcomingTicketSection extends ConsumerWidget {
  const UpcomingTicketSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myTicketsProvider('upcoming'));
    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: Space.md),
        child: SkeletonCard(height: 124),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (page) {
        if (page.items.isEmpty) return const SizedBox.shrink();
        final ticket = page.items.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              'Upcoming trip',
              action: page.items.length > 1 ? 'All (${page.items.length})' : null,
              onAction: () => context.go(Routes.tickets),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: TicketPreviewCard(
                ticket: ticket,
                highlight: true,
                onTap: () => context.push(Routes.ticket(ticket.id)),
              ),
            ),
          ],
        );
      },
    );
  }
}
