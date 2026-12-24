import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/home_providers.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/home/widgets/home_header.dart';
import 'package:smartbus/ui/screens/home/widgets/journey_search_card.dart';
import 'package:smartbus/ui/screens/home/widgets/quick_actions.dart';
import 'package:smartbus/ui/screens/home/widgets/routes_section.dart';
import 'package:smartbus/ui/screens/home/widgets/upcoming_ticket_section.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(myTicketsProvider('upcoming'));
    ref.invalidate(popularRoutesProvider);
    ref.invalidate(frequentRoutesProvider);
    ref.invalidate(notificationsProvider);
    try {
      await ref.read(myTicketsProvider('upcoming').future);
    } catch (_) {
      // Sections render their own error states.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            // One box so the search card paints above the header it overlaps
            // (a viewport paints earlier slivers on top of later ones).
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeHeader(),
                  Transform.translate(
                    offset: const Offset(0, -HomeHeader.overlap),
                    child: const ContentWidth(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: Space.md),
                        child: FadeSlideIn(index: 1, child: JourneySearchCard()),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, Space.md - HomeHeader.overlap),
                    child: ContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const FadeSlideIn(index: 2, child: QuickActions()),
                          const FadeSlideIn(index: 3, child: UpcomingTicketSection()),
                          RoutesSection(
                            title: 'Popular routes',
                            provider: popularRoutesProvider,
                          ),
                          RoutesSection(
                            title: 'Routes you use',
                            provider: frequentRoutesProvider,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
