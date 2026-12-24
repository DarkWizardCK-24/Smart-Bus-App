import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartbus/core/config/app_assets.dart';
import 'package:smartbus/core/themes/tokens.dart';

/// SVG from [AppAssets] with an icon fallback when the file is missing.
class AppSvg extends StatelessWidget {
  const AppSvg(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallbackIcon = Icons.directions_bus_rounded,
    this.semanticLabel,
  });

  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!AssetRegistry.has(asset)) return _fallback();
    return SvgPicture.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      semanticsLabel: semanticLabel,
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    final size = [width, height].whereType<double>().fold<double>(
        64, (a, b) => a < b ? a : b);
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Icon(fallbackIcon, size: size * 0.6, color: AppColors.sky),
      ),
    );
  }
}

/// Lottie from [AppAssets] with an icon/progress fallback.
class AppLottie extends StatelessWidget {
  const AppLottie(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.repeat = true,
    this.fallback,
    this.controller,
    this.onLoaded,
  });

  final String asset;
  final double? width;
  final double? height;
  final bool repeat;
  final Widget? fallback;
  final AnimationController? controller;
  final void Function(LottieComposition)? onLoaded;

  @override
  Widget build(BuildContext context) {
    final fb = SizedBox(
      width: width,
      height: height,
      child: Center(
        child: fallback ??
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
      ),
    );
    if (!AssetRegistry.has(asset)) return fb;
    return Lottie.asset(
      asset,
      width: width,
      height: height,
      repeat: repeat,
      controller: controller,
      onLoaded: onLoaded,
      errorBuilder: (_, _, _) => fb,
    );
  }
}
