import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/services/location_service.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// Why the location lookup failed, with a settings link when that helps.
class LocationErrorRow extends StatelessWidget {
  const LocationErrorRow({super.key, required this.message, this.issue});
  final String message;
  final LocationIssue? issue;

  @override
  Widget build(BuildContext context) => Row(children: [
        const Icon(Icons.location_off_outlined, size: 16, color: AppColors.warning),
        const SizedBox(width: 6),
        Expanded(
          child: Text(message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.warning)),
        ),
        if (issue == LocationIssue.deniedForever || issue == LocationIssue.serviceOff)
          TextButton(onPressed: () => openLocationSettings(issue!), child: const Text('Settings')),
      ]);
}
