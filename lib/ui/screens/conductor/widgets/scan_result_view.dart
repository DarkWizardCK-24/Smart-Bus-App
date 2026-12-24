import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/conductor/widgets/previous_validation_card.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scan_result_banner.dart';
import 'package:smartbus/ui/screens/conductor/widgets/scanned_ticket_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

/// Full-screen result for one validation. Only the backend result is shown.
class ScanResultView extends StatelessWidget {
  const ScanResultView({super.key, required this.outcome, required this.onNext, this.onClose});
  final ValidationOutcome outcome;
  final VoidCallback onNext;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final tk = outcome.ticket;
    final prev = outcome.previousValidation;
    return ColoredBox(
      color: AppColors.white,
      child: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(Space.lg),
                  children: [
                    ScanResultBanner(outcome: outcome),
                    if (prev != null) ...[
                      const SizedBox(height: Space.md),
                      FadeSlideIn(index: 1, child: PreviousValidationCard(previous: prev)),
                    ],
                    if (tk != null) ...[
                      const SizedBox(height: Space.md),
                      FadeSlideIn(index: 2, child: ScannedTicketCard(ticket: tk, scannedAt: outcome.scannedAt)),
                    ] else ...[
                      const SizedBox(height: Space.md),
                      InfoRow('Scanned', Fmt.dateTime(outcome.scannedAt)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Row(children: [
                  if (onClose != null) ...[
                    OutlinedButton(onPressed: onClose, child: const Text('Done')),
                    const SizedBox(width: Space.sm),
                  ],
                  Expanded(
                    child: GradientButton(
                      label: 'Scan next',
                      icon: Icons.qr_code_scanner_rounded,
                      onPressed: onNext,
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
