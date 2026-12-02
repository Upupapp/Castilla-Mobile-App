import 'package:flutter/painting.dart';

/// The opening film's illustration colours (lib/screens/splash/opening_film.dart):
/// "Takipsilim", Sorsogon Bay at sunset sliding into twilight (owner's choice,
/// 2026-12-02).
///
/// These are the natural colours of a real scene (water, bamboo, canvas,
/// coconuts), which the app palette does not hold; the owner asked for the
/// film to look realistic rather than drawn in the interface's colours. The
/// sky, land and sea live in the scene shader (shaders/opening_scene.frag).
/// They belong to the artwork, not to the interface: never use them for UI.
class OpeningColors {
  OpeningColors._();

  /// The sky without the shader: the still fallback, sunset into deep water.
  static const navy = Color(0xFF5C2A3A);
  static const seaFallbackTop = Color(0xFF8A3E3A);
  static const seaFallbackDeep = Color(0xFF2A0F14);

  /// Foam, spray and highlights on the water.
  static const cloud = Color(0xFFFFFDF6);

  /// The drop of spring water and the rings round the seal.
  static const blue = Color(0xFFB7E2E0);
  static const dropLight = Color(0xFFD8F1EE);

  /// The gold flare and its hot centre.
  static const gold = Color(0xFFFFC978);
  static const flareCore = Color(0xFFFFFBEE);

  /// Deep shadow (the fish's eye), and the soft shadow under the name.
  static const shade = Color(0xFF3A2418);
  static const textShadow = Color(0xFF2A0A0E);

  /// The sunset's warm light where it falls on things.
  static const sunsetWarm = Color(0xFFFFC98A);
  static const rimLight = Color(0xFFFFE3B0);

  // Fish: silver, with grey-blue backs.
  static const fishBack = Color(0xFF3E5560);
  static const fishFin = Color(0xFF708A93);

  // The banca: its hull, trim, waterline and weathering.
  static const hullLit = Color(0xFFF7F2E8);
  static const hullMid = Color(0xFFE2D9C8);
  static const hullShade = Color(0xFF9F9686);
  static const hullWaterline = Color(0xFF2E3A3A);
  static const hullPlank = Color(0xFF7A7064);
  static const hullGrime = Color(0xFF6E6252);
  static const hullTrim = Color(0xFF8E2F33);
  static const boatShadow = Color(0xFF0B2A2B);

  // Its outrigger: bamboo arms and a jointed float.
  static const bamboo = Color(0xFF8C7A4E);
  static const bambooLit = Color(0xFFE0CF9A);
  static const bambooFar = Color(0xFF9C8A5E);
  static const bambooNode = Color(0xFF5E5030);

  // Mast, rigging and the weathered canvas sail.
  static const mastWood = Color(0xFF5A4128);
  static const rope = Color(0xFF3B2C1E);
  static const sailLit = Color(0xFFD57A5E);
  static const sail = Color(0xFFB3483C);
  static const sailShade = Color(0xFF7E2D2A);
  static const sailSeam = Color(0xFF5E211F);
  static const sailGlow = Color(0xFFFFD9A6);

  // The cargo: coconuts for copra, abaca bundles, a basket of camote.
  static const coconutLit = Color(0xFF9DB35A);
  static const coconutShade = Color(0xFF4F6A22);
  static const coconutDryLit = Color(0xFFA9845A);
  static const coconutDryShade = Color(0xFF5E4024);
  static const abacaBundleLit = Color(0xFFF2E9C8);
  static const abacaBundleShade = Color(0xFFC9B884);
  static const abacaStrand = Color(0xFF9E8D5C);
  static const abacaTie = Color(0xFF6E3B24);
  static const camote = Color(0xFF8E3B5A);
  static const basketLit = Color(0xFFB58E5A);
  static const basketShade = Color(0xFF7A5A34);
  static const basketWeave = Color(0xFF5A4024);
}
