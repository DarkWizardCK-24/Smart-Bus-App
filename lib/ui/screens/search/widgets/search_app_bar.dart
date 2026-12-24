import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/date_format_cache.dart';
import 'package:smartbus/core/utils/formatters.dart';

/// Gradient app bar with the journey, its date and previous / next day.
class SearchAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const SearchAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(journeyFormProvider);
    final t = Theme.of(context).textTheme;
    void shift(int days) =>
        ref.read(journeyFormProvider.notifier).setDate(form.date.add(Duration(days: days)));
    return AppBar(
      toolbarHeight: 58,
      flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppGradients.night)),
      foregroundColor: Colors.white,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${form.from?.title ?? ''} → ${form.to?.title ?? ''}',
              style: t.titleLarge?.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          Text(DateFormatCache.day(form.date), style: t.bodySmall?.copyWith(color: AppColors.softBlue)),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Previous day',
          onPressed: form.date.isAfter(Fmt.todayIst()) ? () => shift(-1) : null,
          icon: const Icon(Icons.chevron_left_rounded),
          color: Colors.white,
          disabledColor: Colors.white38,
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: () => shift(1),
          icon: const Icon(Icons.chevron_right_rounded),
          color: Colors.white,
        ),
      ],
    );
  }
}
