import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/home/widgets/journey_date_row.dart';
import 'package:smartbus/ui/screens/home/widgets/place_field.dart';
import 'package:smartbus/ui/screens/home/widgets/swap_button.dart';
import 'package:smartbus/ui/screens/search/widgets/stop_picker.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:smartbus/ui/widgets/route_line.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

/// From / To / date + "Search buses".
class JourneySearchCard extends ConsumerWidget {
  const JourneySearchCard({super.key});

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final form = ref.read(journeyFormProvider);
    final today = Fmt.todayIst();
    final horizon = ref.read(configProvider).horizonDays;
    final last = today.add(Duration(days: horizon > 0 ? horizon - 1 : 0));
    final picked = await showDatePicker(
      context: context,
      initialDate: form.date.isBefore(today) ? today : form.date,
      firstDate: today,
      lastDate: last,
      helpText: 'Travel date',
    );
    if (picked != null) ref.read(journeyFormProvider.notifier).setDate(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(journeyFormProvider);
    final ctrl = ref.read(journeyFormProvider.notifier);

    return AppCard(
      radius: Radii.cardLg,
      padding: const EdgeInsets.fromLTRB(Space.md, 4, Space.md, Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 101,
            child: Row(children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: RouteLine(),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(children: [
                  PlaceField(
                    label: 'From',
                    place: form.from,
                    onTap: () async {
                      final p = await pickPlace(context, title: 'Leaving from');
                      if (p != null) ctrl.setFrom(p);
                    },
                  ),
                  const Divider(),
                  PlaceField(
                    label: 'To',
                    place: form.to,
                    onTap: () async {
                      final p = await pickPlace(context, title: 'Going to');
                      if (p != null) ctrl.setTo(p);
                    },
                  ),
                ]),
              ),
              const SizedBox(width: Space.sm),
              SwapButton(onPressed: ctrl.swap),
            ]),
          ),
          const SizedBox(height: Space.xs),
          JourneyDateRow(
            date: form.date,
            onChanged: ctrl.setDate,
            onPick: () => _pickDate(context, ref),
          ),
          const SizedBox(height: Space.sm),
          GradientButton(
            label: 'Search buses',
            icon: Icons.search_rounded,
            onPressed: () {
              if (!form.complete) {
                AppToast.info(context, 'Choose where you are leaving from and going to.');
                return;
              }
              if (form.from == form.to) {
                AppToast.info(context, 'Source and destination must be different.');
                return;
              }
              context.push(Routes.search);
            },
          ),
        ],
      ),
    );
  }
}
