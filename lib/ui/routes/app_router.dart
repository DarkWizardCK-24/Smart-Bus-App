import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/ui/animations/page_transitions.dart';
import 'package:smartbus/ui/routes/passenger_shell.dart';
import 'package:smartbus/ui/routes/redirect.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/auth/forgot_password_screen.dart';
import 'package:smartbus/ui/screens/auth/login_screen.dart';
import 'package:smartbus/ui/screens/auth/register_screen.dart';
import 'package:smartbus/ui/screens/booking/booking_success_screen.dart';
import 'package:smartbus/ui/screens/booking/passengers_screen.dart';
import 'package:smartbus/ui/screens/booking/review_pay_screen.dart';
import 'package:smartbus/ui/screens/bus/bus_number_screen.dart';
import 'package:smartbus/ui/screens/conductor/conductor_dashboard_screen.dart';
import 'package:smartbus/ui/screens/conductor/scanner_screen.dart';
import 'package:smartbus/ui/screens/home/home_screen.dart';
import 'package:smartbus/ui/screens/onboarding/onboarding_screen.dart';
import 'package:smartbus/ui/screens/profile/notifications_screen.dart';
import 'package:smartbus/ui/screens/profile/profile_screen.dart';
import 'package:smartbus/ui/screens/search/search_results_screen.dart';
import 'package:smartbus/ui/screens/splash/splash_screen.dart';
import 'package:smartbus/ui/screens/tickets/booking_details_screen.dart';
import 'package:smartbus/ui/screens/tickets/my_tickets_screen.dart';
import 'package:smartbus/ui/screens/tickets/ticket_screen.dart';
import 'package:smartbus/ui/screens/trip/trip_map_screen.dart';

/// Bridges auth changes into go_router's refresh.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (prev?.status != next.status ||
          prev?.showConductorHome != next.showConductorHome ||
          prev?.profile?.id != next.profile?.id) {
        notifyListeners();
      }
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthListenable(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) =>
        resolveRedirect(ref.read(authControllerProvider), state.uri.toString()),
    routes: [
      GoRoute(path: Routes.splash, pageBuilder: (_, s) => fadePage(s, const SplashScreen())),
      GoRoute(path: Routes.onboarding, pageBuilder: (_, s) => fadePage(s, const OnboardingScreen())),
      GoRoute(path: Routes.login, pageBuilder: (_, s) => fadePage(s, const LoginScreen())),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(path: Routes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      ShellRoute(
        pageBuilder: (_, s, child) =>
            fadePage(s, PassengerShell(location: s.uri.path, child: child)),
        routes: [
          GoRoute(path: Routes.home, pageBuilder: (_, s) => fadePage(s, const HomeScreen())),
          GoRoute(path: Routes.tickets, pageBuilder: (_, s) => fadePage(s, const MyTicketsScreen())),
          GoRoute(path: Routes.notifications, pageBuilder: (_, s) => fadePage(s, const NotificationsScreen())),
          GoRoute(path: Routes.profile, pageBuilder: (_, s) => fadePage(s, const ProfileScreen())),
        ],
      ),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchResultsScreen()),
      GoRoute(
        path: Routes.busNumber,
        builder: (_, s) => BusNumberScreen(initialQuery: s.uri.queryParameters['q']),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (_, s) => TripMapScreen(
          tripId: s.pathParameters['id']!,
          initialBoardingStopId: s.uri.queryParameters['boarding'],
          initialDestinationStopId: s.uri.queryParameters['destination'],
          viewOnly: s.uri.queryParameters['view'] == '1',
        ),
      ),
      GoRoute(path: Routes.passengers, builder: (_, _) => const PassengersScreen()),
      GoRoute(path: Routes.review, builder: (_, _) => const ReviewPayScreen()),
      GoRoute(
        path: '/booking-success/:ticketId',
        pageBuilder: (_, s) => fadePage(s, BookingSuccessScreen(ticketId: s.pathParameters['ticketId']!)),
      ),
      GoRoute(path: '/ticket/:id', builder: (_, s) => TicketScreen(ticketId: s.pathParameters['id']!)),
      GoRoute(path: '/booking/:id', builder: (_, s) => BookingDetailsScreen(bookingId: s.pathParameters['id']!)),
      GoRoute(
        path: Routes.conductor,
        pageBuilder: (_, s) => fadePage(s, const ConductorDashboardScreen()),
        routes: [
          GoRoute(
            path: 'scan/:tripId',
            builder: (_, s) => ScannerScreen(tripId: s.pathParameters['tripId']!),
          ),
        ],
      ),
    ],
  );
});
