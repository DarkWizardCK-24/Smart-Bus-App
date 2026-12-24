import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/search/widgets/filters_sheet.dart';
import 'package:smartbus/ui/screens/search/widgets/results_bar.dart';
import 'package:smartbus/ui/screens/search/widgets/results_list.dart';
import 'package:smartbus/ui/screens/search/widgets/search_app_bar.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(journeyFormProvider);
    final filters = ref.watch(searchFiltersProvider);
    final async = ref.watch(searchResultsProvider);

    if (!form.complete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.home);
      });
      return const Scaffold();
    }

    Future<void> openFilters() async {
      final res = await showFiltersSheet(
        context,
        current: filters,
        operators: async.value?.operators ?? const [],
      );
      if (res != null) ref.read(searchFiltersProvider.notifier).set(res);
    }

    return Scaffold(
      appBar: const SearchAppBar(),
      body: Column(
        children: [
          ResultsBar(
            total: async.isLoading ? null : async.value?.total,
            activeFilters: filters.activeCount,
            onFilters: openFilters,
          ),
          Expanded(
            child: async.when(
              skipLoadingOnRefresh: false,
              loading: () => const ContentWidth(child: SkeletonList(itemHeight: 210)),
              error: (e, _) => ErrorState(
                message: ApiException.from(e).message,
                onRetry: () => ref.invalidate(searchResultsProvider),
              ),
              data: (res) => ResultsList(items: res.items),
            ),
          ),
        ],
      ),
    );
  }
}
