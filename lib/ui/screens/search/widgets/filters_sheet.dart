import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/search_filters.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/screens/search/widgets/filter_slider.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

const _timeSlots = <(String, String?, String?)>[
  ('Any time', null, null),
  ('Before 6 AM', null, '06:00'),
  ('6 AM – 12 PM', '06:00', '12:00'),
  ('12 PM – 6 PM', '12:00', '18:00'),
  ('After 6 PM', '18:00', null),
];

const _sorts = [('departure', 'Earliest departure'), ('fare', 'Lowest fare'), ('duration', 'Fastest')];

Future<SearchFilters?> showFiltersSheet(
  BuildContext context, {
  required SearchFilters current,
  required List<Operator> operators,
}) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
    builder: (_) => _FiltersSheet(current: current, operators: operators),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.current, required this.operators});
  final SearchFilters current;
  final List<Operator> operators;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late String? _category = widget.current.category;
  late String? _operator = widget.current.operatorId;
  late String? _after = widget.current.departAfter;
  late String? _before = widget.current.departBefore;
  late double? _maxFare = widget.current.maxFarePaise?.toDouble();
  late double? _maxDuration = widget.current.maxDurationMin?.toDouble();
  late String _sort = widget.current.sort;

  void _reset() => setState(() {
        _category = null;
        _operator = null;
        _after = null;
        _before = null;
        _maxFare = null;
        _maxDuration = null;
        _sort = 'departure';
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Row(children: [
              Text('Filters & sort', style: t.titleLarge),
              const Spacer(),
              TextButton(onPressed: _reset, child: const Text('Reset')),
            ]),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.all(Space.md),
              children: [
                Text('Sort by', style: t.titleSmall),
                const SizedBox(height: Space.xs),
                Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
                  for (final (v, label) in _sorts)
                    ChoiceChip(label: Text(label), selected: _sort == v, onSelected: (_) => setState(() => _sort = v)),
                ]),
                const SizedBox(height: Space.lg),
                Text('Bus type', style: t.titleSmall),
                const SizedBox(height: Space.xs),
                Wrap(spacing: Space.xs, children: [
                  FilterChip(
                    label: const Text('AC'),
                    avatar: const Icon(Icons.ac_unit_rounded, size: 16),
                    selected: _category == 'ac',
                    onSelected: (v) => setState(() => _category = v ? 'ac' : null),
                  ),
                  FilterChip(
                    label: const Text('Non-AC'),
                    avatar: const Icon(Icons.air_rounded, size: 16),
                    selected: _category == 'non_ac',
                    onSelected: (v) => setState(() => _category = v ? 'non_ac' : null),
                  ),
                ]),
                const SizedBox(height: Space.lg),
                Text('Departure time', style: t.titleSmall),
                const SizedBox(height: Space.xs),
                Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
                  for (final (label, a, b) in _timeSlots)
                    ChoiceChip(
                      label: Text(label),
                      selected: _after == a && _before == b,
                      onSelected: (_) => setState(() {
                        _after = a;
                        _before = b;
                      }),
                    ),
                ]),
                if (widget.operators.isNotEmpty) ...[
                  const SizedBox(height: Space.lg),
                  Text('Operator', style: t.titleSmall),
                  const SizedBox(height: Space.xs),
                  Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [
                    ChoiceChip(label: const Text('All'), selected: _operator == null, onSelected: (_) => setState(() => _operator = null)),
                    for (final o in widget.operators)
                      ChoiceChip(label: Text(o.name), selected: _operator == o.id, onSelected: (_) => setState(() => _operator = o.id)),
                  ]),
                ],
                const SizedBox(height: Space.lg),
                FilterSlider(
                  title: 'Max fare (1 adult)',
                  min: 5000,
                  max: 200000,
                  divisions: 39,
                  value: _maxFare,
                  format: (v) => Fmt.money(v.round()),
                  onChanged: (v) => setState(() => _maxFare = v),
                ),
                FilterSlider(
                  title: 'Max duration',
                  min: 30,
                  max: 600,
                  divisions: 19,
                  value: _maxDuration,
                  format: (v) => Fmt.duration(v.round()),
                  onChanged: (v) => setState(() => _maxDuration = v),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: GradientButton(
                label: 'Apply',
                onPressed: () => Navigator.pop(
                  context,
                  SearchFilters(
                    category: _category,
                    operatorId: _operator,
                    departAfter: _after,
                    departBefore: _before,
                    maxFarePaise: _maxFare?.round(),
                    maxDurationMin: _maxDuration?.round(),
                    sort: _sort,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
