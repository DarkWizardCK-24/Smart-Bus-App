import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/routes/routes.dart';

/// Bottom navigation around the four main passenger screens.
class PassengerShell extends ConsumerWidget {
  const PassengerShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const _paths = [Routes.home, Routes.tickets, Routes.notifications, Routes.profile];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(notificationsProvider).value?.unread ?? 0;
    final index = _paths.indexOf(location).clamp(0, _paths.length - 1);
    Widget alerts(IconData icon) => Badge(
          isLabelVisible: unread > 0,
          label: Text(unread > 99 ? '99+' : '$unread'),
          child: Icon(icon),
        );
    return PopScope(
      // Android back returns to Home before leaving the app.
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        body: child,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.white,
            boxShadow: [BoxShadow(color: Color(0x140B2350), blurRadius: 20, offset: Offset(0, -4))],
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) {
              if (i != index) context.go(_paths[i]);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.confirmation_number_outlined),
                selectedIcon: Icon(Icons.confirmation_number_rounded),
                label: 'Tickets',
              ),
              NavigationDestination(
                icon: alerts(Icons.notifications_none_rounded),
                selectedIcon: alerts(Icons.notifications_rounded),
                label: 'Alerts',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
