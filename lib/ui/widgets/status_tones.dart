import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/ui/widgets/status_pill.dart';

PillTone tripTone(String status) => switch (status) {
      'in_progress' => PillTone.success,
      'completed' => PillTone.neutral,
      'cancelled' => PillTone.error,
      _ => PillTone.info,
    };

String tripStatusLabel(String status) => switch (status) {
      'in_progress' => 'In progress',
      'completed' => 'Completed',
      'cancelled' => 'Cancelled',
      _ => 'Scheduled',
    };

PillTone bookingTone(String s) => switch (s) {
      'confirmed' => PillTone.success,
      'pending_payment' || 'refund_pending' => PillTone.warning,
      'cancelled' || 'payment_failed' => PillTone.error,
      _ => PillTone.neutral,
    };

/// Pills for trip status and delay.
List<Widget> tripStatusPills(String status, int delay, {bool dense = false}) => [
      if (status == 'in_progress')
        StatusPill('On the way', dense: dense, tone: PillTone.info, icon: Icons.near_me_rounded),
      if (status == 'cancelled')
        StatusPill('Cancelled', dense: dense, tone: PillTone.error),
      if (status == 'completed')
        StatusPill('Completed', dense: dense, tone: PillTone.neutral),
      if (delay > 0)
        StatusPill('Late ${delay}m', dense: dense, tone: PillTone.warning, icon: Icons.schedule_rounded),
    ];

PillTone ticketTone(TicketStatus s) => switch (s) {
      TicketStatus.active => PillTone.success,
      TicketStatus.used => PillTone.info,
      TicketStatus.cancelled => PillTone.error,
      TicketStatus.expired => PillTone.neutral,
    };
