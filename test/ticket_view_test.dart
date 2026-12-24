import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/app_theme.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_view.dart';

import 'helpers.dart';

Widget _wrap(Ticket t) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: SingleChildScrollView(child: TicketView(ticket: t))),
    );

void main() {
  // Use icon fallbacks so looping Lottie / SVG loading does not affect tests.
  setUp(() => AssetRegistry.debugSet(<String>{}));
  tearDown(() => AssetRegistry.debugSet(null));

  testWidgets('active ticket shows QR and instruction', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    final t = Ticket.fromJson(fixture('ticket_active.json'));
    await tester.pumpWidget(_wrap(t));
    await tester.pump();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Show this QR code to your conductor'), findsOneWidget);
    expect(find.text('BUS JOURNEY TICKET'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Ticket Verified'), findsNothing);
  });

  testWidgets('used ticket never shows a QR and shows verified state', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    final t = Ticket.fromJson(fixture('derived_ticket_used.json'));
    await tester.pumpWidget(_wrap(t));
    await tester.pump();
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Ticket Verified'), findsOneWidget);
    expect(find.textContaining('Validated on'), findsOneWidget);
  });

  testWidgets('active status but stale payload: still no QR when status flips', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    // Status updated locally to used while payload was present: must hide QR.
    final active = Ticket.fromJson(fixture('ticket_active.json'));
    final flipped = active.copyWith(status: TicketStatus.used);
    expect(flipped.qrPayload, isNotNull);
    await tester.pumpWidget(_wrap(flipped));
    await tester.pump();
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Ticket Verified'), findsOneWidget);
  });

  testWidgets('cancelled ticket shows cancelled state without QR', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    final t = Ticket.fromJson(fixture('ticket_active.json'))
        .copyWith(status: TicketStatus.cancelled, clearQr: true);
    await tester.pumpWidget(_wrap(t));
    await tester.pump();
    expect(find.byType(QrImageView), findsNothing);
    expect(find.text('Ticket Cancelled'), findsOneWidget);
  });
}
