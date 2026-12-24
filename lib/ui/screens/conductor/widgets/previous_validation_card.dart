import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/conductor.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/formatters.dart';
import 'package:smartbus/ui/widgets/app_card.dart';
import 'package:smartbus/ui/widgets/info_row.dart';

class PreviousValidationCard extends StatelessWidget {
  const PreviousValidationCard({super.key, required this.previous});
  final PreviousValidation previous;

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.warningSoft,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Previous validation',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.warning)),
          InfoRow('Validated at', Fmt.dateTime(previous.usedAt)),
          if (previous.sameTrip != null) InfoRow('Same trip', previous.sameTrip! ? 'Yes' : 'No'),
          if (previous.byYou != null) InfoRow('Scanned by you', previous.byYou! ? 'Yes' : 'No'),
        ]),
      );
}
