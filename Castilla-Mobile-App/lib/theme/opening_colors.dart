import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The opening film's illustration colours (lib/screens/splash/opening_film.dart),
/// from the owner's "Pilar Opening Animation" design (2026-12-01), carried over from the Pilar app.
///
/// The film is the sea of Sorsogon Bay at dusk, so its water keeps its own
/// blues below (the shaders in shaders/opening_*.frag use the same ones);
/// the seal's gold and the rice and palm greens come from [AppColors]. These
/// belong to the artwork, not to the interface: never use them for UI.
class OpeningColors {
  OpeningColors._();

  /// The night sky over the bay (the sea shader's NAVY).
  static const navy = Color(0xFF09295F);

  /// Foam and spray (the shaders' CLOUD).
  static const cloud = Color(0xFFE8F2FF);

  /// Lit water: the drop, and the ripple that opens the seal (the shader's BLUE).
  static const blue = Color(0xFF3989D5);

  // From the app palette.
  static const gold = AppColors.gold500;
  static const green = AppColors.emerald500;

  /// The sea without shaders: the horizon's blue into the deep.
  static const seaFallbackTop = Color(0xFF123F7A);
  static const seaFallbackDeep = Color(0xFF061A3D);

  /// The water drop's lit side.
  static const dropLight = Color(0xFF78B4EB);

  /// The gold flare's hot centre.
  static const flareCore = Color(0xFFFFF3D6);

  /// Shadows: under the seal, and behind the name and tagline.
  static const shade = Color(0xFF020A1E);
  static const textShade = Color(0xFF030E24);

  // Rice: leaves dark to light, the stem into the ripe head, the grains.
  static const riceLeafDark = Color(0xFF0C5A3C);
  static const riceLeafLight = Color(0xFF5FBF8F);
  static const riceLeafEdge = Color(0xFFD2F5E1);
  static const riceStemBase = Color(0xFF2F7F4F);
  static const riceStemMid = Color(0xFF8FA94A);
  static const riceHead = Color(0xFFC9A44A);
  static const grainHusk = Color(0xFFB9822A);
  static const grainShine = Color(0xFFFFE8AA);

  // Palm: the back frond in shade, the front one in light.
  static const palmRachisShade = Color(0xFF0E5A3D);
  static const palmRachisLight = Color(0xFF2A8A5C);
  static const palmLeafShadeA = Color(0xFF0D5F40);
  static const palmLeafShadeB = Color(0xFF0A4A33);
  static const palmLeafLight = Color(0xFF2FA874);
  static const palmEdgeShade = Color(0xFFAAE6C8);
  static const palmEdgeLight = Color(0xFFD7FAE8);
}
