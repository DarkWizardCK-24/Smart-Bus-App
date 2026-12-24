import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/booking.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/info_row.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

class TicketJourneyBody extends StatelessWidget {
  const TicketJourneyBody({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final b = booking;
    final counts = b.counts;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Place(label: 'FROM', name: b.boarding.name, time: b.boarding.time)),
              const Padding(
                padding: EdgeInsets.only(top: 16, left: 4, right: 4),
                child: Icon(Icons.arrow_forward_rounded, size: 22, color: AppColors.royal),
              ),
              Expanded(
                child: _Place(
                  label: 'TO',
                  name: b.destination.name,
                  time: b.destination.time,
                  end: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          Container(
            padding: const EdgeInsets.symmetric(vertical: Space.xs, horizontal: Space.xs),
            decoration: BoxDecoration(
              color: AppColors.blueGrey,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _Cell('BUS', b.bus.busNumber),
                _Cell('CLASS', b.bus.isAc ? 'AC' : 'Non-AC'),
                _Cell('DATE', _shortDate(b.serviceDate)),
                _Cell('DISTANCE', Fmt.distance(b.distanceM)),
              ],
            ),
          ),
          const SizedBox(height: Space.sm),
          if (b.bus.operator != null)
            Row(children: [
              const Icon(Icons.business_rounded, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text('Operated by ${b.bus.operator!.name}', style: t.bodySmall),
              ),
            ]),
          const SizedBox(height: Space.sm),
          Text('PASSENGERS', style: _label(t)),
          const SizedBox(height: 6),
          Row(children: [
            _Count('Adult', counts.adult),
            _Count('Kids', counts.kids),
            _Count('Ladies', counts.ladies),
            _Count('Total', b.totalPassengers, strong: true),
          ]),
          const SizedBox(height: Space.sm),
          Text('FARE', style: _label(t)),
          const SizedBox(height: 2),
          for (final l in b.passengers)
            InfoRow(
              '${passengerCategoryLabel(l.category)} × ${l.quantity} @ ${Fmt.money(l.unitFarePaise)}',
              Fmt.money(l.subtotalPaise),
            ),
          const Divider(height: Space.md),
          Row(
            children: [
              Text('Total', style: t.titleMedium),
              const SizedBox(width: Space.xs),
              if (b.isConfirmed || b.payments.any((p) => p.status == 'captured'))
                const StatusPill('Paid', tone: PillTone.success, dense: true, icon: Icons.check_rounded),
              const Spacer(),
              Text(Fmt.money(b.totalPaise),
                  style: t.headlineSmall?.copyWith(color: AppColors.navy)),
            ],
          ),
        ],
      ),
    );
  }

  static String _shortDate(String ymd) {
    final d = DateTime.tryParse(ymd);
    if (d == null) return ymd;
    const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]}';
  }
}

TextStyle? _label(TextTheme t) => t.labelSmall?.copyWith(
    letterSpacing: 1.2, fontWeight: FontWeight.w700, color: AppColors.textMuted);

class _Place extends StatelessWidget {
  const _Place({required this.label, required this.name, this.time, this.end = false});
  final String label;
  final String name;
  final DateTime? time;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final align = end ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(label, style: _label(t)),
        Text(Fmt.time(time),
            style: t.headlineMedium?.copyWith(color: AppColors.navy)),
        Text(
          name,
          textAlign: end ? TextAlign.right : TextAlign.left,
          style: t.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: _label(t)?.copyWith(fontSize: 10, letterSpacing: 0.8)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: t.titleSmall?.copyWith(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.label, this.n, {this.strong = false});
  final String label;
  final int n;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: strong ? AppColors.softBlue : AppColors.white,
          border: Border.all(color: strong ? AppColors.softBlue : AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Text('$n', style: t.titleMedium?.copyWith(color: strong ? AppColors.navy : null)),
          Text(label, style: t.bodySmall),
        ]),
      ),
    );
  }
}
