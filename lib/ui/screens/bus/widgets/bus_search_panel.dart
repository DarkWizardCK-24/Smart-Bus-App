import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/date_format_cache.dart';
import 'package:smartbus/ui/widgets/content_width.dart';

/// Bus number field + travel date.
class BusSearchPanel extends StatelessWidget {
  const BusSearchPanel({
    super.key,
    required this.controller,
    required this.date,
    required this.autofocus,
    required this.onSearch,
    required this.onPickDate,
  });
  final TextEditingController controller;
  final DateTime date;
  final bool autofocus;
  final VoidCallback onSearch;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.white,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, Space.xs),
            child: Column(children: [
              TextField(
                controller: controller,
                autofocus: autofocus,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch(),
                decoration: InputDecoration(
                  hintText: 'e.g. MH14SB1101 or 1101',
                  prefixIcon: const Icon(Icons.directions_bus_outlined),
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    icon: const Icon(Icons.search_rounded),
                    onPressed: onSearch,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.event_rounded, size: 18, color: AppColors.royal),
                const SizedBox(width: 6),
                Text(DateFormatCache.day(date), style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                IconButton(
                  tooltip: 'Change date',
                  color: AppColors.royal,
                  onPressed: onPickDate,
                  icon: const Icon(Icons.edit_calendar_rounded, size: 20),
                ),
              ]),
            ]),
          ),
        ),
      );
}
