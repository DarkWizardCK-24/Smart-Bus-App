import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/profile/widgets/booking_history_card.dart';
import 'package:smartbus/ui/screens/profile/widgets/edit_profile_dialog.dart';
import 'package:smartbus/ui/screens/profile/widgets/profile_header_card.dart';
import 'package:smartbus/ui/screens/profile/widgets/profile_menu_card.dart';
import 'package:smartbus/ui/screens/profile/widgets/support_card.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/section_header.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _sectionPadding = EdgeInsets.fromLTRB(4, Space.lg, 4, Space.xs);

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final p = ref.read(authControllerProvider).profile;
    if (p == null) return;
    final auth = ref.read(authControllerProvider.notifier);
    final edit = await showEditProfileDialog(context, p);
    if (edit == null || !context.mounted) return;
    try {
      final updated = await ref
          .read(profileRepositoryProvider)
          .updateProfile(fullName: edit.fullName, phone: edit.phone);
      auth.updateProfile(updated);
      if (context.mounted) AppToast.success(context, 'Profile updated.');
    } catch (e) {
      if (context.mounted) AppToast.error(context, ApiException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(authControllerProvider).profile;
    final config = ref.watch(configProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            color: AppColors.error,
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          ContentWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FadeSlideIn(child: ProfileHeaderCard(profile: profile, onEdit: () => _edit(context, ref))),
              const SizedBox(height: Space.md),
              const FadeSlideIn(index: 1, child: ProfileMenuCard()),
              const SectionHeader('Booking & payment history', padding: _sectionPadding),
              const FadeSlideIn(index: 2, child: BookingHistoryCard()),
              const SectionHeader('Support', padding: _sectionPadding),
              FadeSlideIn(
                index: 3,
                child: SupportCard(phone: config.supportPhone, email: config.supportEmail),
              ),
              const SizedBox(height: Space.lg),
            ]),
          ),
        ],
      ),
    );
  }
}
