import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/place.dart';
import 'package:smartbus/core/providers/search_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/route_line.dart';

/// Two cities joined by the route line. One tap searches the route.
class RouteTile extends ConsumerWidget {
  const RouteTile({super.key, required this.route});
  final PopularRoute route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    Widget end(String city, String stop) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(city, style: t.titleMedium?.copyWith(color: AppColors.night, height: 1.15), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(stop, style: t.bodySmall?.copyWith(fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        );
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      onTap: () {
        final ctrl = ref.read(journeyFormProvider.notifier);
        ctrl.setFrom(Place.stop(route.from));
        ctrl.setTo(Place.stop(route.to));
        context.push(Routes.search);
      },
      child: Row(children: [
        const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: RouteLine()),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [end(route.from.city, route.from.name), end(route.to.city, route.to.name)],
          ),
        ),
      ]),
    );
  }
}
