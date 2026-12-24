import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/models/account.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/pop_in.dart';

/// Avatar, contact details and roles.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.profile, required this.onEdit});
  final Profile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(gradient: AppGradients.night, borderRadius: Radii.cardLg),
      child: Row(children: [
        PopIn(
          child: CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.marigold,
            child: Text((p?.displayName ?? 'S').characters.first.toUpperCase(),
                style: t.headlineMedium?.copyWith(color: AppColors.night)),
          ),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p?.displayName ?? '', style: t.titleLarge?.copyWith(color: Colors.white)),
            Text(p?.email ?? '', style: t.bodyMedium?.copyWith(color: AppColors.softBlue)),
            if (p?.phone != null) Text(p!.phone!, style: t.bodySmall?.copyWith(color: AppColors.softBlue)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, children: [
              for (final r in p?.roles ?? const <String>[])
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Text(r, style: t.labelSmall?.copyWith(color: Colors.white)),
                ),
            ]),
          ]),
        ),
        IconButton(
          tooltip: 'Edit profile',
          color: Colors.white,
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
      ]),
    );
  }
}
