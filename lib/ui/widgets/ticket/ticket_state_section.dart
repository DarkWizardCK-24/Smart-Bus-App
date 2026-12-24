import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/models/ticket.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_media.dart';

class TicketStateSection extends StatelessWidget {
  const TicketStateSection({super.key, required this.ticket});
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (ticket.canShowQr) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.softBlue, width: 2),
            ),
            child: QrImageView(
              data: ticket.qrPayload!,
              size: 220,
              backgroundColor: Colors.white,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.navy),
              dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square, color: AppColors.navy),
              semanticsLabel: 'Ticket QR code',
            ),
          ),
          const SizedBox(height: Space.sm),
          Text('Show this QR code to your conductor',
              style: t.titleSmall, textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(ticket.ticketNumber,
              style: t.bodyMedium?.copyWith(
                  letterSpacing: 2, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        ],
      );
    }
    switch (ticket.status) {
      case TicketStatus.used:
        return Column(children: [
          const AppLottie(
            AppAssets.lottieTicketVerified,
            width: 150,
            height: 150,
            repeat: false,
            fallback: Icon(Icons.verified_rounded, size: 96, color: AppColors.success),
          ),
          Text('Ticket Verified',
              style: t.headlineSmall?.copyWith(color: AppColors.success)),
          const SizedBox(height: 4),
          Text(
            ticket.usedAt == null
                ? 'Validated by your conductor'
                : 'Validated on ${Fmt.dateTime(ticket.usedAt)}',
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ]);
      case TicketStatus.cancelled:
        return _StatusBlock(
          icon: Icons.cancel_rounded,
          color: AppColors.error,
          title: 'Ticket Cancelled',
          message: ticket.booking?.cancelReason ??
              'This ticket was cancelled and can no longer be used.',
        );
      case TicketStatus.expired:
        return const _StatusBlock(
          icon: Icons.hourglass_disabled_rounded,
          color: AppColors.textMuted,
          title: 'Ticket Expired',
          message: 'The validity window for this journey has ended.',
        );
      case TicketStatus.active:
        return const _StatusBlock(
          icon: Icons.qr_code_2_rounded,
          color: AppColors.warning,
          title: 'QR code unavailable',
          message: 'Pull to refresh to load your QR code.',
        );
    }
  }
}

class _StatusBlock extends StatelessWidget {
  const _StatusBlock({required this.icon, required this.color, required this.title, required this.message});
  final IconData icon;
  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Column(children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
          child: Icon(icon, size: 52, color: color),
        ),
        const SizedBox(height: Space.sm),
        Text(title, style: t.headlineSmall?.copyWith(color: color)),
        const SizedBox(height: 4),
        Text(message,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
      ]),
    );
  }
}
