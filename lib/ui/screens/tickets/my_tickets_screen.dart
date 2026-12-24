import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/ui/screens/tickets/widgets/ticket_list.dart';

const _tabs = [('upcoming', 'Upcoming'), ('used', 'Used'), ('cancelled', 'Cancelled'), ('expired', 'Expired')];

class MyTicketsScreen extends ConsumerWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Counts come with any page; use the upcoming request.
    final counts = ref.watch(myTicketsProvider('upcoming')).value?.counts;
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My tickets'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (key, label) in _tabs)
                Tab(text: counts == null ? label : '$label (${counts.of(key)})'),
            ],
          ),
        ),
        body: TabBarView(children: [for (final (key, _) in _tabs) TicketList(status: key)]),
      ),
    );
  }
}
