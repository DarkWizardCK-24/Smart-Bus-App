import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/providers/app_providers.dart';
import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/core/services/api_exception.dart';
import 'package:smartbus/core/themes/tokens.dart';
import 'package:smartbus/ui/widgets/ghat_scene.dart';
import 'package:smartbus/ui/screens/splash/widgets/splash_brand.dart';
import 'package:smartbus/ui/screens/splash/widgets/splash_error.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    try {
      ref.invalidate(remoteConfigProvider);
      await Future.wait([
        ref.read(remoteConfigProvider.future),
        Future<void>.delayed(const Duration(milliseconds: 1200)),
      ]);
      await ref.read(authControllerProvider.notifier).restore();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = ApiException.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GhatScene(
        roadInset: 72,
        busWidth: 150,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const SplashBrand(),
                  const Spacer(flex: 2),
                  if (_error == null)
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                    )
                  else
                    SplashError(message: _error!, onRetry: _start),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
