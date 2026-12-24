import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';
import 'package:smartbus/ui/widgets/ticket_preview_card.dart';

class TicketList extends ConsumerWidget {
  const TicketList({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myTicketsProvider(status));
    return async.when(
      loading: () => const ContentWidth(child: SkeletonList(count: 3, itemHeight: 124)),
      error: (e, _) => ErrorState(
        message: ApiException.from(e).message,
        onRetry: () => ref.invalidate(myTicketsProvider(status)),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return EmptyState(
            title: switch (status) {
              'upcoming' => 'No upcoming trips',
              'used' => 'No used tickets yet',
              'cancelled' => 'No cancelled tickets',
              _ => 'No expired tickets',
            },
            message: status == 'upcoming' ? 'Book a bus and your ticket will appear here.' : null,
            illustration: AppAssets.emptyTickets,
            fallbackIcon: Icons.confirmation_number_outlined,
            actionLabel: status == 'upcoming' ? 'Search buses' : null,
            onAction: () => context.go(Routes.home),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(myTicketsProvider(status)),
          child: ListView.separated(
            padding: const EdgeInsets.all(Space.md),
            itemCount: page.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
            itemBuilder: (context, i) {
              final tk = page.items[i];
              return ContentWidth(
                child: FadeSlideIn(
                  index: i,
                  child: TicketPreviewCard(
                    ticket: tk,
                    onTap: () => context.push(Routes.ticket(tk.id)),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
