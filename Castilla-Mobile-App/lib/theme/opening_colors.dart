import 'app_colors.dart';

/// The opening film's illustration colours (lib/screens/splash/opening_film.dart):
/// Castilla's own film, "Habi" (2026-12-02), painted in the app's palette.
///
/// Every colour here is an [AppColors] token: the sky and sea are Castilla
/// Deep, the light on the water is Seal Gold, the fish and camote Castilla Red,
/// the plants the app's greens. These names belong to the artwork,
/// not to the interface: never use them for UI.
class OpeningColors {
  OpeningColors._();

  /// The sky over the bay (the sea shader's NAVY).
  static const navy = AppColors.navy900;

  /// Foam, spray and glints (the shader's CLOUD).
  static const cloud = AppColors.gold50;

  /// Lit water: the drop, the river, and the ripple that opens the seal (the shader's BLUE).
  static const blue = AppColors.gold400;

  static const gold = AppColors.gold500;
  static const goldLight = AppColors.gold300;
  static const green = AppColors.emerald500;

  /// Water: its lit top and the deep.
  static const seaFallbackTop = AppColors.navy700;
  static const seaFallbackDeep = AppColors.navy950;

  /// The water drop's lit side.
  static const dropLight = AppColors.gold300;

  /// The sun's and the gold flare's hot centre.
  static const flareCore = AppColors.gold50;

  /// Shadows: under the seal, and behind the name and tagline.
  static const shade = AppColors.navy950;
  static const textShade = AppColors.navy950;

  // The shore at dawn: Malawmawan Island and the mainland hills, in silhouette.
  static const islandShade = AppColors.navy800;
  static const hillShade = AppColors.navy950;
  static const sand = AppColors.gold200;

  // Fish: a red back into a pale gold belly.
  static const fishBack = AppColors.brand600;
  static const fishFin = AppColors.brand300;

  // Leaves, dark to light, and their lit edge (abaca and gabi).
  static const leafDark = AppColors.emerald700;
  static const leafLight = AppColors.green500;
  static const leafEdge = AppColors.emerald50;

  // Abaca: the pseudostem, base to crown, and its pale fibre.
  static const abacaStemBase = AppColors.gold700;
  static const abacaStemTop = AppColors.gold400;
  static const abacaFibre = AppColors.gold100;

  // Root crops: the soil, and camote's red skin.
  static const soilDark = AppColors.navy950;
  static const soilLight = AppColors.navy800;
  static const camote = AppColors.brand600;
  static const camoteShine = AppColors.brand300;

  // The coconut palm (copra): its ringed trunk and its nuts.
  static const trunkDark = AppColors.gold700;
  static const trunkLight = AppColors.gold600;
  static const nutGreen = AppColors.emerald700;
  static const nutBrown = AppColors.gold700;

  // Palm fronds: the back ones in shade, the front ones in light.
  static const palmRachisShade = AppColors.emerald700;
  static const palmRachisLight = AppColors.emerald500;
  static const palmLeafShadeA = AppColors.green700;
  static const palmLeafShadeB = AppColors.emerald700;
  static const palmLeafLight = AppColors.green500;
  static const palmEdgeShade = AppColors.emerald50;
  static const palmEdgeLight = AppColors.emerald50;
}
