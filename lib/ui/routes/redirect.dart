import 'package:smartbus/core/providers/auth_controller.dart';
import 'package:smartbus/ui/routes/routes.dart';

const _publicRoutes = [
  Routes.onboarding,
  Routes.login,
  Routes.register,
  Routes.forgotPassword,
];

/// Pure redirect rule (unit tested). Returns the path to go to, or null.
String? resolveRedirect(AuthState s, String location) {
  final path = Uri.parse(location).path;
  if (s.status == AuthStatus.unknown) {
    return path == Routes.splash ? null : Routes.splash;
  }
  final isPublic = _publicRoutes.contains(path);
  if (!s.isSignedIn) {
    if (path == Routes.splash) {
      return s.onboardingSeen ? Routes.login : Routes.onboarding;
    }
    return isPublic ? null : Routes.login;
  }
  final home = s.showConductorHome ? Routes.conductor : Routes.home;
  if (path == Routes.splash || isPublic) return home;
  if (path.startsWith(Routes.conductor) && !s.isConductor) return Routes.home;
  if (path == Routes.home && s.showConductorHome) return Routes.conductor;
  return null;
}
