import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartbus/core/models/journey_form.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/models/search_filters.dart';
import 'package:smartbus/core/models/trip.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/value_provider.dart';
import 'package:smartbus/core/utils/formatters.dart';

class JourneyFormController extends Notifier<JourneyForm> {
  @override
  JourneyForm build() => JourneyForm(date: Fmt.todayIst());

  void setFrom(Place p) => state = state.copyWith(from: p);
  void setTo(Place p) => state = state.copyWith(to: p);
  void setDate(DateTime d) => state = state.copyWith(date: d);
  void swap() => state = JourneyForm(from: state.to, to: state.from, date: state.date);
  void set(JourneyForm f) => state = f;
}

final journeyFormProvider =
    NotifierProvider<JourneyFormController, JourneyForm>(JourneyFormController.new);

final searchFiltersProvider = valueProvider<SearchFilters>(const SearchFilters());

final searchResultsProvider = FutureProvider.autoDispose<SearchResponse>((ref) async {
  final form = ref.watch(journeyFormProvider);
  final filters = ref.watch(searchFiltersProvider);
  if (!form.complete) return const SearchResponse();
  return ref.read(catalogRepositoryProvider).searchBuses(
        date: form.dateYmd,
        from: form.from!,
        to: form.to!,
        filters: filters,
      );
});
