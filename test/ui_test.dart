import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/models/catalog.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/providers/conductor_providers.dart';
import 'package:smartbus/core/providers/home_providers.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/themes/app_theme.dart';
import 'package:smartbus/ui/animations/animated_count.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/auth/login_screen.dart';
import 'package:smartbus/ui/screens/auth/register_screen.dart';
import 'package:smartbus/ui/screens/booking/booking_success_screen.dart';
import 'package:smartbus/ui/screens/conductor/conductor_dashboard_screen.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_view.dart';
import 'package:smartbus/ui/screens/home/home_screen.dart';
import 'package:smartbus/ui/screens/onboarding/onboarding_screen.dart';
import 'package:smartbus/ui/screens/profile/notifications_screen.dart';
import 'package:smartbus/ui/screens/profile/profile_screen.dart';
import 'package:smartbus/ui/screens/tickets/booking_details_screen.dart';
import 'package:smartbus/ui/screens/tickets/my_tickets_screen.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

import 'helpers.dart';

List<PopularRoute> _routes() =>
    (fixture('routes_popular.json')['items'] as List).map(PopularRoute.fromJson).toList();

Widget _app(Widget home) => ProviderScope(
      retry: (_, _) => null,
      overrides: [
        myTicketsProvider.overrideWith((ref, _) async => TicketPage.fromJson(fixture('tickets_my.json'))),
        notificationsProvider.overrideWith((ref) async => NotificationPage.fromJson(fixture('notifications.json'))),
        bookingDetailProvider.overrideWith((ref, _) async => Booking.fromJson(fixture('booking_detail.json'))),
        myBookingsProvider.overrideWith((ref) async => [Booking.fromJson(fixture('booking_detail.json'))]),
        popularRoutesProvider.overrideWith((ref) async => _routes()),
        frequentRoutesProvider.overrideWith((ref) async => _routes()),
        conductorDashboardProvider.overrideWith(
            (ref) async => ConductorDashboard.fromJson(fixture('conductor_dashboard.json'))),
        recentScansProvider.overrideWith((ref) async => <Scan>[]),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: home),
    );

/// The default test font is much wider than ours and would overflow.
Future<void> _loadFonts() async {
  final families = {
    'Inter': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    'Manrope': ['SemiBold', 'Bold', 'ExtraBold'],
  };
  for (final MapEntry(key: family, value: weights) in families.entries) {
    final loader = FontLoader(family);
    for (final w in weights) {
      final bytes = File('assets/fonts/$family-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);
  setUp(() => AssetRegistry.debugSet(<String>{}));
  tearDown(() => AssetRegistry.debugSet(null));

  void phone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('screens build at phone width', () {
    final screens = <String, (Widget, String)>{
      'login': (const LoginScreen(), 'Welcome back'),
      'register': (const RegisterScreen(), 'Create your account'),
      'onboarding': (const OnboardingScreen(), 'Find your bus in seconds'),
      'home': (const HomeScreen(), 'Search buses'),
      'profile': (const ProfileScreen(), 'My tickets'),
      'notifications': (const NotificationsScreen(), 'Notifications'),
      'my tickets': (const MyTicketsScreen(), 'My tickets'),
      'booking details': (const BookingDetailsScreen(bookingId: 'x'), 'Fare'),
      'booking success': (const BookingSuccessScreen(ticketId: 'x'), 'Booking confirmed!'),
      'conductor': (const ConductorDashboardScreen(), 'Scans today'),
      'scan result': (
        Scaffold(
          body: ScanResultView(
            outcome: ValidationOutcome.fromJson(fixture('derived_validate_already_used.json')),
            onNext: () {},
          ),
        ),
        'Previous validation',
      ),
    };
    for (final MapEntry(key: name, value: (screen, text)) in screens.entries) {
      testWidgets(name, (tester) async {
        phone(tester);
        await tester.pumpWidget(_app(screen));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(find.text(text), findsWidgets);
      });
    }
  });

  testWidgets('a new toast replaces the current one, then disappears', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(_app(Scaffold(body: Builder(builder: (c) {
      context = c;
      return const SizedBox();
    }))));
    AppToast.info(context, 'First');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('First'), findsOneWidget);
    AppToast.error(context, 'Second');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Second'), findsNothing);
    FToast().removeQueuedCustomToasts();
  });

  testWidgets('entrance animation ends fully visible and honours reduced motion', (tester) async {
    double opacity() => tester.widget<FadeTransition>(find.descendant(
        of: find.byType(FadeSlideIn), matching: find.byType(FadeTransition))).opacity.value;
    await tester.pumpWidget(const MaterialApp(home: FadeSlideIn(index: 2, child: Text('hi'))));
    expect(opacity(), 0);
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(), 1);

    await tester.pumpWidget(MaterialApp(
      key: UniqueKey(),
      home: const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: FadeSlideIn(index: 2, child: Text('hi')),
      ),
    ));
    expect(opacity(), 1);
  });

  testWidgets('animated count settles on its value', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedCount(42)));
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);
  });
}
