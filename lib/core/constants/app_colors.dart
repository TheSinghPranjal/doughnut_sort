import 'package:flutter/painting.dart';

/// Surface decoration drawn on top of a doughnut's icing.
enum DoughnutTexture {
  starStripes,
  rainbowSprinkles,
  polkaDots,
  sugarGrain,
  chocoSprinkles,
  stars,
  zigzag,
  confetti,
  hearts,
  swirl,
}

class DoughnutSpec {
  const DoughnutSpec(
    this.name,
    this.primary,
    this.highlight,
    this.shadow,
    this.texture, {
    this.dough = const Color(0xFFE9B36B),
    this.doughShadow = const Color(0xFFC98A45),
  });
  final String name;

  /// Icing colors.
  final Color primary;
  final Color highlight;
  final Color shadow;
  final DoughnutTexture texture;

  /// Visible dough underneath the icing.
  final Color dough;
  final Color doughShadow;
}

class AppColors {
  AppColors._();

  // Table / background (peach, as in the reference art)
  static const background = Color(0xFFF3BE9F);
  static const backgroundCenter = Color(0xFFF9D2B8);
  static const backgroundEdge = Color(0xFFE9A484);
  static const tableDiamond = Color(0xFFF7C9AC);

  // Doughnut stand
  static const standBase = Color(0xFFF4F1EE);
  static const standBaseShadow = Color(0xFFC9C2BC);
  static const pegLight = Color(0xFFE6E6EA);
  static const pegDark = Color(0xFF9A9AA4);
  static const tubeSelected = Color(0xFFFFFFFF);

  // Text directly on the peach table
  static const ink = Color(0xFF5A2D2A);
  static const inkMuted = Color(0xFF8A5249);

  // UI
  static const panel = Color(0xFF6A3530);
  static const panelDark = Color(0xFF45201F);
  static const panelBorder = Color(0xFFFFB3C7);
  static const lavender = Color(0xFFFFB3C7); // frosting pink accent
  static const buttonTop = Color(0xFFFF8FB1);
  static const buttonBottom = Color(0xFFE0457B);
  static const badge = Color(0xFFFF3B4E);
  static const gold = Color(0xFFFFB81F);
  static const success = Color(0xFF3DDC84);
  static const danger = Color(0xFFE5243B);
  static const textMuted = Color(0xFFE9C9C0);

  /// Doughnut palette. Index = colorId. Each color also has its own texture
  /// so doughnuts stay distinguishable beyond hue alone.
  static const doughnuts = <DoughnutSpec>[
    DoughnutSpec(
      'Orange',
      Color(0xFFFF9A1F),
      Color(0xFFFFC45E),
      Color(0xFFD9650A),
      DoughnutTexture.starStripes,
    ),
    DoughnutSpec(
      'Grape',
      Color(0xFF9B5BE0),
      Color(0xFFD2AEFF),
      Color(0xFF5E2DA8),
      DoughnutTexture.rainbowSprinkles,
    ),
    DoughnutSpec(
      'Mint',
      Color(0xFF6FCB5A),
      Color(0xFFB4F2A0),
      Color(0xFF3C8F31),
      DoughnutTexture.polkaDots,
    ),
    DoughnutSpec(
      'Blueberry',
      Color(0xFF3F8EF2),
      Color(0xFF9CCBFF),
      Color(0xFF1D58B8),
      DoughnutTexture.sugarGrain,
    ),
    DoughnutSpec(
      'Strawberry',
      Color(0xFFFFB8C9),
      Color(0xFFFFE3EA),
      Color(0xFFE7849D),
      DoughnutTexture.rainbowSprinkles,
    ),
    DoughnutSpec(
      'Lemon',
      Color(0xFFFFE06B),
      Color(0xFFFFF4B8),
      Color(0xFFE5B52E),
      DoughnutTexture.chocoSprinkles,
    ),
    DoughnutSpec(
      'Cherry',
      Color(0xFFE63B4F),
      Color(0xFFFF8E98),
      Color(0xFFA81830),
      DoughnutTexture.sugarGrain,
    ),
    DoughnutSpec(
      'Aqua',
      Color(0xFF39D2D6),
      Color(0xFFA6F7F4),
      Color(0xFF138E98),
      DoughnutTexture.stars,
    ),
    DoughnutSpec(
      'Vanilla',
      Color(0xFFFFF3E0),
      Color(0xFFFFFFFF),
      Color(0xFFD9BE9A),
      DoughnutTexture.zigzag,
    ),
    DoughnutSpec(
      'Chocolate',
      Color(0xFF8A4B2A),
      Color(0xFFC98A5E),
      Color(0xFF52280F),
      DoughnutTexture.swirl,
    ),
    DoughnutSpec(
      'Pistachio',
      Color(0xFFB2D93A),
      Color(0xFFE2F58F),
      Color(0xFF759A14),
      DoughnutTexture.hearts,
    ),
    DoughnutSpec(
      'Midnight',
      Color(0xFF4A4FC4),
      Color(0xFFA0A6FF),
      Color(0xFF262A80),
      DoughnutTexture.confetti,
    ),
  ];

  static DoughnutSpec doughnut(int colorId) =>
      doughnuts[colorId % doughnuts.length];
}
