import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/animations/fade_slide_in.dart';
import 'package:smartbus/ui/animations/pop_in.dart';
import 'package:smartbus/ui/routes/routes.dart';
import 'package:smartbus/ui/widgets/app_media.dart';
import 'package:smartbus/ui/widgets/content_width.dart';
import 'package:smartbus/ui/widgets/gradient_button.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.softWhite),
        child: SafeArea(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                children: [
                  const Spacer(),
                  const PopIn(
                    child: AppLottie(
                      AppAssets.lottieSuccessCheck,
                      width: 200,
                      height: 200,
                      repeat: false,
                      fallback: Icon(Icons.check_circle_rounded, size: 120, color: AppColors.success),
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  FadeSlideIn(
                    index: 2,
                    child: Text('Booking confirmed!', style: t.headlineMedium, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: Space.xs),
                  FadeSlideIn(
                    index: 3,
                    child: Text(
                      'Your ticket is ready. Show its QR code to the conductor when you board.',
                      textAlign: TextAlign.center,
                      style: t.bodyLarge?.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  const Spacer(),
                  GradientButton(
                    label: 'View ticket',
                    icon: Icons.confirmation_number_rounded,
                    onPressed: () => context.go(Routes.ticket(ticketId)),
                  ),
                  const SizedBox(height: Space.sm),
                  TextButton(onPressed: () => context.go(Routes.home), child: const Text('Back to home')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
