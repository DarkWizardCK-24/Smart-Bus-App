import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Upper-limit slider. A null [value] means "Any", which is also the far end.
class FilterSlider extends StatelessWidget {
  const FilterSlider({
    super.key,
    required this.title,
    required this.min,
    required this.max,
    required this.divisions,
    required this.value,
    required this.format,
    required this.onChanged,
  });
  final String title;
  final double min;
  final double max;
  final int divisions;
  final double? value;
  final String Function(double) format;
  final ValueChanged<double?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final label = value == null ? 'Any' : format(value!);
    return Column(children: [
      Row(children: [
        Text(title, style: t.titleSmall),
        const Spacer(),
        Text(label, style: t.titleSmall?.copyWith(color: AppColors.royal)),
      ]),
      Slider(
        min: min,
        max: max,
        divisions: divisions,
        value: value ?? max,
        label: label,
        onChanged: (v) => onChanged(v >= max ? null : v),
      ),
    ]);
  }
}
