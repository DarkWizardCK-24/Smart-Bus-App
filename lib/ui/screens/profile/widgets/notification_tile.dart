import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile(this.n, {super.key});
  final AppNotification n;

  IconData get _icon => switch (n.kind) {
        'booking_confirmed' => Icons.check_circle_outline_rounded,
        'booking_cancelled' => Icons.cancel_outlined,
        'trip_delayed' => Icons.schedule_rounded,
        'ticket_verified' => Icons.verified_outlined,
        'trip_assigned' => Icons.badge_outlined,
        _ => Icons.notifications_none_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ticketId = n.data['ticket_id']?.toString();
    return AppCard(
      padding: const EdgeInsets.all(Space.sm),
      color: n.read ? AppColors.white : const Color(0xFFF5F9FF),
      onTap: ticketId == null ? null : () => context.push(Routes.ticket(ticketId)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: AppColors.softBlue, borderRadius: BorderRadius.circular(10)),
          child: Icon(_icon, size: 18, color: AppColors.royal),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(n.title, style: t.titleSmall)),
              if (!n.read)
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.royal, shape: BoxShape.circle)),
            ]),
            if (n.body != null) Text(n.body!, style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(Fmt.dateTime(n.createdAt), style: t.bodySmall),
          ]),
        ),
      ]),
    );
  }
}
