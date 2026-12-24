import 'package:material_ui/material_ui.dart';

/// Resolves to true when the conductor confirms.
Future<bool> confirmCompleteTrip(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Complete trip?'),
      content: const Text('Location sharing will stop and the trip will be marked completed.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not yet')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Complete'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
