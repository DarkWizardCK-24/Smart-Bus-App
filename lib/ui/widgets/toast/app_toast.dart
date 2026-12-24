import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/toast/toast_card.dart';

enum ToastTone { success, error, info }

/// App-wide toasts. A new toast replaces the one on screen.
///
/// Uses fluttertoast's [FToast] overlay, which is drawn by Flutter and so looks
/// the same on Android, iOS, web and desktop.
class AppToast {
  const AppToast._();

  static void success(BuildContext context, String message) => _show(context, message, ToastTone.success);
  static void error(BuildContext context, String message) => _show(context, message, ToastTone.error);
  static void info(BuildContext context, String message) => _show(context, message, ToastTone.info);

  static void _show(BuildContext context, String message, ToastTone tone) {
    FToast().init(context)
      ..removeQueuedCustomToasts()
      ..showToast(
        toastDuration: Duration(seconds: tone == ToastTone.error ? 4 : 3),
        fadeDuration: const Duration(milliseconds: 220),
        isDismissible: true,
        positionedToastBuilder: (context, child, _) {
          final mq = MediaQuery.of(context);
          return Positioned(
            left: Space.md,
            right: Space.md,
            // Clear of the keyboard and of the screens' bottom action bar.
            bottom: mq.viewInsets.bottom + mq.viewPadding.bottom + 96,
            child: child,
          );
        },
        child: ToastCard(message: message, tone: tone),
      );
  }
}
