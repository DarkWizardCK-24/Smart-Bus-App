import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/ticket_providers.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/screens/profile/widgets/notification_tile.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/empty_state.dart';
import 'package:smartbus/ui/widgets/error_state.dart';
import 'package:smartbus/ui/widgets/skeletons.dart';
import 'package:smartbus/ui/widgets/toast/app_toast.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(profileRepositoryProvider).markAllRead();
      if (!context.mounted) return;
      ref.invalidate(notificationsProvider);
      AppToast.success(context, 'All notifications marked as read.');
    } catch (e) {
      if (context.mounted) AppToast.error(context, ApiException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if ((async.value?.unread ?? 0) > 0)
            TextButton(onPressed: () => _markAll(context, ref), child: const Text('Mark all read')),
        ],
      ),
      body: async.when(
        loading: () => const SkeletonList(count: 5, itemHeight: 84),
        error: (e, _) => ErrorState(
          message: ApiException.from(e).message,
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (page) => page.items.isEmpty
            ? const EmptyState(
                title: 'You\'re all caught up',
                message: 'Booking confirmations, delays and ticket updates will show up here.',
                illustration: AppAssets.emptyTickets,
                fallbackIcon: Icons.notifications_none_rounded,
              )
            : RefreshIndicator(
                onRefresh: () async => ref.invalidate(notificationsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(Space.md),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
                  itemBuilder: (_, i) => ContentWidth(
                    child: FadeSlideIn(index: i, child: NotificationTile(page.items[i])),
                  ),
                ),
              ),
      ),
    );
  }
}
