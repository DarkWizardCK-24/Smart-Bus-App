import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/booking_draft.dart';
import 'package:smartbus/core/models/search_filters.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/booking_draft_provider.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/bus_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';

/// Bus cards for a finished search, or the matching empty state.
class ResultsList extends ConsumerWidget {
  const ResultsList({super.key, required this.items});
  final List<SearchResult> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      final filtered = ref.watch(searchFiltersProvider).activeCount > 0;
      return EmptyState(
        title: 'No buses found',
        message: filtered
            ? 'Try removing some filters or choosing another date.'
            : 'No buses run between these places on this date. Try another date or nearby stop.',
        illustration: AppAssets.emptySearch,
        actionLabel: filtered ? 'Clear filters' : null,
        onAction: () => ref.read(searchFiltersProvider.notifier).set(const SearchFilters()),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(searchResultsProvider),
      child: ListView.separated(
        padding: const EdgeInsets.all(Space.sm),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
        itemBuilder: (context, i) {
          final r = items[i];
          return ContentWidth(
            child: FadeSlideIn(
              index: i,
              child: BusCard(
                result: r,
                onViewRoute: () => context.push(Routes.trip(r.tripId,
                    boarding: r.boarding.stop.id, destination: r.destination.stop.id)),
                onViewBus: () => context
                    .push(Uri(path: Routes.busNumber, queryParameters: {'q': r.bus.busNumber}).toString()),
                onBook: () {
                  ref.read(bookingDraftProvider.notifier).start(BookingDraft.fromSearch(r));
                  context.push(Routes.passengers);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
