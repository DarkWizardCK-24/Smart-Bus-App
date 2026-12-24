import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/booking_draft_provider.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/booking/widgets/journey_summary_card.dart';
import 'package:smartbus/ui/screens/booking/widgets/passengers_bottom_bar.dart';
import 'package:smartbus/ui/screens/booking/widgets/passengers_card.dart';
import 'package:smartbus/ui/screens/booking/widgets/quote_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';

class PassengersScreen extends ConsumerStatefulWidget {
  const PassengersScreen({super.key});

  @override
  ConsumerState<PassengersScreen> createState() => _PassengersScreenState();
}

class _PassengersScreenState extends ConsumerState<PassengersScreen> {
  Timer? _debounce;
  FareQuote? _quote;
  bool _quoting = false;
  String? _error;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requote(immediate: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _requote({bool immediate = false}) {
    _debounce?.cancel();
    setState(() => _quoting = true);
    _debounce = Timer(Duration(milliseconds: immediate ? 0 : 350), _fetchQuote);
  }

  Future<void> _fetchQuote() async {
    final draft = ref.read(bookingDraftProvider);
    if (draft == null) return;
    final seq = ++_seq;
    try {
      final q = await ref.read(bookingRepositoryProvider).quote(draft.selection, draft.counts);
      if (!mounted || seq != _seq) return;
      ref.read(bookingDraftProvider.notifier).update(draft.copyWith(quote: q));
      setState(() {
        _quote = q;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _quote = null;
        _error = ApiException.from(e).message;
      });
    } finally {
      if (mounted && seq == _seq) setState(() => _quoting = false);
    }
  }

  void _change(PassengerCounts c) {
    final draft = ref.read(bookingDraftProvider);
    if (draft == null) return;
    ref.read(bookingDraftProvider.notifier).update(draft.copyWith(counts: c, clearQuote: true));
    _requote();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(bookingDraftProvider);
    final max = ref.watch(configProvider).maxPassengers;
    if (draft == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Passengers')),
        body: EmptyState(
          title: 'No journey selected',
          message: 'Search for a bus and pick your stops first.',
          actionLabel: 'Go home',
          onAction: () => context.go(Routes.home),
        ),
      );
    }
    final c = draft.counts;
    final ready = _quote != null && !_quoting && _quote!.totalPassengers == c.total;

    return Scaffold(
      appBar: AppBar(title: const Text('Passengers')),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideIn(child: JourneySummaryCard(draft: draft)),
                const SizedBox(height: Space.md),
                FadeSlideIn(
                  index: 1,
                  child: PassengersCard(
                    counts: c,
                    maxPassengers: max,
                    quote: _quote,
                    onChanged: _change,
                  ),
                ),
                const SizedBox(height: Space.md),
                FadeSlideIn(
                  index: 2,
                  child: QuoteCard(quote: _quote, loading: _quoting, error: _error, onRetry: _requote),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: PassengersBottomBar(
        passengers: c.total,
        totalPaise: ready ? _quote!.totalPaise : null,
        onReview: () => context.push(Routes.review),
      ),
    );
  }
}
