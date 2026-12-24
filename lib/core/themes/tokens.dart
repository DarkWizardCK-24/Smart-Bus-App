import 'package:material_ui/material_ui.dart';

/// SmartBus design tokens. One light theme only.
class AppColors {
  const AppColors._();

  static const night = Color(0xFF0B2350);
  static const navy = Color(0xFF123B73);
  static const royal = Color(0xFF2563EB);
  static const sky = Color(0xFF60A5FA);
  static const softBlue = Color(0xFFDBEAFE);
  static const white = Color(0xFFFFFFFF);
  static const blueGrey = Color(0xFFF2F6FC);

  /// Destination-board amber. Reserved for the main action and the drop-off end.
  static const marigold = Color(0xFFFFB224);
  static const marigoldSoft = Color(0xFFFFF3D9);

  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const error = Color(0xFFDC2626);

  static const successSoft = Color(0xFFDCFCE7);
  static const warningSoft = Color(0xFFFEF3C7);
  static const errorSoft = Color(0xFFFEE2E2);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);
  static const textMuted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const divider = Color(0xFFE2E8F0);
}

class AppGradients {
  const AppGradients._();

  static const navyRoyal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy, AppColors.royal],
  );
  static const marigold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFC145), AppColors.marigold],
  );
  static const night = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.night, AppColors.navy],
  );
  static const royalSky = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.royal, AppColors.sky],
  );
  static const skyWhite = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.sky, AppColors.white],
  );
  static const softWhite = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.softBlue, AppColors.white],
  );
  static const ticketHeader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.navy, AppColors.royal, AppColors.sky],
    stops: [0, 0.6, 1],
  );
  static const success = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF15803D), AppColors.success],
  );
}

/// Compact spacing scale.
class Space {
  const Space._();
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double xxxl = 40;
}

class Radii {
  const Radii._();
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 22;
  static const double pill = 999;

  static final card = BorderRadius.circular(md);
  static final cardLg = BorderRadius.circular(lg);
}

class Shadows {
  const Shadows._();
  static const card = [
    BoxShadow(
      color: Color(0x12123B73),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];
  static const raised = [
    BoxShadow(
      color: Color(0x332563EB),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
  static const action = [
    BoxShadow(
      color: Color(0x4DF59E0B),
      blurRadius: 14,
      offset: Offset(0, 5),
    ),
  ];
}

class Fonts {
  const Fonts._();
  static const body = 'Inter';
  static const heading = 'Manrope';
}

/// Max content width so tablets and the web do not stretch layouts.
const double kMaxContentWidth = 600;
