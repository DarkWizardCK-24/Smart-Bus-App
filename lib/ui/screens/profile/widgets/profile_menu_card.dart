import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_card.dart';

/// Tickets, notifications and (for conductors) the mode switch.
class ProfileMenuCard extends ConsumerWidget {
  const ProfileMenuCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConductor = ref.watch(authControllerProvider).isConductor;
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        ListTile(
          leading: const Icon(Icons.confirmation_number_outlined),
          title: const Text('My tickets'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.go(Routes.tickets),
        ),
        const Divider(indent: 56),
        ListTile(
          leading: const Icon(Icons.notifications_none_rounded),
          title: const Text('Notifications'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (unread > 0) Badge(label: Text('$unread')),
            const Icon(Icons.chevron_right_rounded),
          ]),
          onTap: () => context.go(Routes.notifications),
        ),
        if (isConductor) ...[
          const Divider(indent: 56),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Switch to conductor mode'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              await ref.read(authControllerProvider.notifier).setPassengerView(false);
              if (context.mounted) context.go(Routes.conductor);
            },
          ),
        ],
      ]),
    );
  }
}
