import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/services/ticket_status_watcher.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/screens/tickets/widgets/ticket_actions.dart';
import 'package:smartbus/ui/widgets/bus_loader.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/ticket/ticket_view.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  TicketStatusWatcher? _watcher;
  Ticket? _ticket;
  bool _downloading = false;

  @override
  void initState() {
    super.initState();
    _watcher = TicketStatusWatcher(
      ticketId: widget.ticketId,
      fetchStatus: () => ref.read(bookingRepositoryProvider).ticketStatus(widget.ticketId),
      onStatus: _onStatus,
    )..start();
  }

  @override
  void dispose() {
    _watcher?.dispose();
    super.dispose();
  }

  void _onStatus(TicketStatusSnapshot s) {
    final current = _ticket ?? ref.read(ticketProvider(widget.ticketId)).value;
    if (!mounted || current == null || s.status == current.status) return;
    // Status flipped (e.g. validated by the conductor): never keep a QR.
    setState(() {
      _ticket = current.copyWith(
          status: s.status, usedAt: s.usedAt, clearQr: s.status != TicketStatus.active);
    });
    ref.invalidate(ticketProvider(widget.ticketId));
    ref.invalidate(myTicketsProvider('upcoming'));
    if (s.status == TicketStatus.used) AppToast.success(context, 'Ticket verified. Have a good journey!');
  }

  Future<void> _downloadPdf(Ticket t) async {
    setState(() => _downloading = true);
    try {
      final bytes = await ref.read(bookingRepositoryProvider).ticketPdf(t.id);
      final name = 'SmartBus-${t.ticketNumber}.pdf';
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
        fileNameOverrides: [name],
        subject: 'SmartBus ticket ${t.ticketNumber}',
      ));
    } catch (e) {
      if (mounted) AppToast.error(context, ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _share(Ticket t) async {
    final b = t.booking;
    final text = b == null
        ? 'SmartBus ticket ${t.ticketNumber}'
        : 'SmartBus ticket ${t.ticketNumber}\n'
            '${b.boarding.name} → ${b.destination.name}\n'
            '${Fmt.serviceDate(b.serviceDate)}, departs ${Fmt.time(b.boarding.time)}\n'
            'Bus ${b.bus.busNumber} · ${b.totalPassengers} passenger(s)';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: 'SmartBus ticket'));
    } catch (_) {
      if (mounted) AppToast.info(context, 'Sharing is not available on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(ticketProvider(widget.ticketId));
    final config = ref.watch(configProvider);
    ref.listen(ticketProvider(widget.ticketId), (_, next) {
      if (next.hasValue) setState(() => _ticket = next.value);
    });
    final ticket = _ticket ?? async.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your ticket'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
        ),
      ),
      body: ticket == null
          ? async.hasError
              ? ErrorState(
                  message: ApiException.from(async.error!).message,
                  onRetry: () => ref.invalidate(ticketProvider(widget.ticketId)),
                )
              : const BusLoader(message: 'Loading ticket…')
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(ticketProvider(widget.ticketId));
                await ref.read(ticketProvider(widget.ticketId).future).catchError((_) => ticket);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.xl),
                children: [
                  ContentWidth(
                    maxWidth: 460,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FadeSlideIn(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            child: TicketView(
                              key: ValueKey(ticket.status),
                              ticket: ticket,
                              supportPhone: config.supportPhone,
                            ),
                          ),
                        ),
                        const SizedBox(height: Space.sm),
                        TicketActions(
                          ticket: ticket,
                          downloading: _downloading,
                          onPdf: () => _downloadPdf(ticket),
                          onShare: () => _share(ticket),
                        ),
                        if (ticket.isActive) ...[
                          const SizedBox(height: Space.sm),
                          Text(
                            'This ticket updates automatically when the conductor scans it.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
