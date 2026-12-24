import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/core/utils/validators.dart';

typedef ProfileEdit = ({String fullName, String phone});

/// Resolves to the validated values, or null when cancelled.
Future<ProfileEdit?> showEditProfileDialog(BuildContext context, Profile profile) =>
    showDialog<ProfileEdit>(context: context, builder: (_) => _EditProfileDialog(profile));

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog(this.profile);
  final Profile profile;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName ?? '');
  late final _phone = TextEditingController(text: widget.profile.phone ?? '');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.pop(context, (fullName: _name.text.trim(), phone: _phone.text.trim()));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Edit profile'),
        content: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: validateName,
            ),
            const SizedBox(height: Space.sm),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: validateOptionalPhone,
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      );
}
