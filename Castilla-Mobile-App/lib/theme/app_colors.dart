import 'package:flutter/material.dart';

/// Castilla's palette, taken from eBPCO (the Municipality of Castilla's
/// building-permit system: eBPCO-Mobile-App's lib/theme/app_colors.dart and
/// the gen-eBPCO castilla preset's colours, 2026-12-02). The anchors are
/// eBPCO's; every other step of each scale is derived from its anchor's hue
/// and checked for WCAG AA contrast (test/design_standard_test.dart):
///
/// | Name             | Hex       | Token            | Role                                   |
/// |------------------|-----------|------------------|----------------------------------------|
/// | Castilla Deep    | `#5C0B12` | [navy900]        | Headers, navigation, primary text      |
/// | Castilla Red     | `#C81E2C` | [brand500]       | Primary brand, filled buttons          |
/// | Red, pressed     | `#A5182A` | [brand600]       | Pressed and emphasis states            |
/// | Blush            | `#FDF6F6` | [brand50]        | Backgrounds, information cards         |
/// | Seal Gold        | `#CC9A2E` | [gold500]        | Accent, important highlights           |
/// | Gold, deep       | `#8C6210` | [gold700]        | Gold text; Tulong's module colour      |
/// | Gold Light       | `#FFE096` | [gold300]        | The preset's accent                    |
/// | Soft White       | `#FAFAFC` | [softWhite]      | Main app background (eBPCO gray-50)    |
///
/// White text on Castilla Red is 5.7:1, so filled buttons use the brand red
/// itself. eBPCO's page background (#F4F5F7) is not used: muted text on it
/// is 4.40:1, below AA; its gray-50 keeps 4.6:1.
///
/// The token names (navy/brand/gold/emerald/rose) are kept from the app this
/// one was copied from, so every call site picks up the Castilla palette
/// without changing: "navy" now means Castilla Deep and "brand" Castilla Red.
/// Do not invent colours outside this file.
class AppColors {
  AppColors._();

  // "Navy" — headers / hero / dark surfaces. Anchor: Castilla Deep (navy900).
  static const navy950 = Color(0xFF3D070C);
  static const navy900 = Color(0xFF5C0B12);
  static const navy800 = Color(0xFF6E0F18);
  static const navy700 = Color(0xFF82141F);
  static const navy600 = Color(0xFF961A27);

  // Brand — primary (red). Anchors: eBPCO primary-50/100, primary-500
  // (brand500, the filled-button red) and primary-600 (brand600).
  static const brand50 = Color(0xFFFDF6F6);
  static const brand100 = Color(0xFFFDECEB);
  static const brand200 = Color(0xFFF8CDD0);
  static const brand300 = Color(0xFFEE9AA1);
  static const brand400 = Color(0xFFDC4A56);
  static const brand500 = Color(0xFFC81E2C);
  static const brand600 = Color(0xFFA5182A);
  static const brand700 = Color(0xFF8A1422);
  static const brand800 = Color(0xFF70101B);
  static const brand900 = Color(0xFF5C0B12);

  // Gold — the seal's gold rope, used sparingly for accents (eBPCO gold-50,
  // -100, -500, -600, -700 and the preset's accent #FFE096).
  static const gold50 = Color(0xFFFDF8EE);
  static const gold100 = Color(0xFFFAEFD6);
  static const gold200 = Color(0xFFFCEBC0);
  static const gold300 = Color(0xFFFFE096);
  static const gold400 = Color(0xFFDDB050);
  static const gold500 = Color(0xFFCC9A2E);
  static const gold600 = Color(0xFFB8860F);
  static const gold700 = Color(0xFF8C6210);

  /// Soft White — the main app background.
  static const softWhite = Color(0xFFFAFAFC);

  // Slate — neutrals (Tailwind's default slate scale, as used throughout
  // the Web Admin for text/background/border on top of the custom tokens).
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);

  // Status system colors (Tailwind defaults) — must match badge.blade.php's
  // universal status system exactly. Each pair is [tint-bg, solid-dot/text].
  static const blue500 = Color(0xFF3B82F6);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue50 = Color(0xFFEFF6FF);
  static const amber500 = Color(0xFFF59E0B);
  static const amber700 = Color(0xFFB45309);
  static const amber50 = Color(0xFFFFFBEB);
  static const indigo500 = Color(0xFF6366F1);
  static const indigo700 = Color(0xFF4338CA);
  static const indigo50 = Color(0xFFEEF2FF);
  static const purple500 = Color(0xFFA855F7);
  static const purple700 = Color(0xFF7E22CE);
  static const purple50 = Color(0xFFFAF5FF);
  // Tailwind sky-*, which is what the Web Admin's `bg-sky-50 text-sky-700
  // bg-sky-500` classes on the `Resubmitted` badge resolve to. Not a new
  // colour invented here: every status hex in this file is the Tailwind
  // default the shared badge component already uses (orange-500 #F97316,
  // emerald-50 #ECFDF5, purple-50 #FAF5FF ... all verified matching).
  static const sky500 = Color(0xFF0EA5E9);
  static const sky700 = Color(0xFF0369A1);
  static const sky50 = Color(0xFFF0F9FF);
  static const orange500 = Color(0xFFF97316);
  static const orange700 = Color(0xFFC2410C);
  static const orange50 = Color(0xFFFFF7ED);
  // Success green — eBPCO's success tint and text shade (emerald50,
  // emerald700); emerald500 is one step deeper than eBPCO's #16A34A so white
  // text on it passes AA (5.0:1).
  static const emerald500 = Color(0xFF15803D);
  static const emerald700 = Color(0xFF166534);
  static const emerald50 = Color(0xFFE7FBEF);
  // Danger red — eBPCO danger-500 (rose600) and danger-100 (rose50).
  static const rose500 = Color(0xFFEF4444);
  static const rose600 = Color(0xFFDC2626);
  static const rose700 = Color(0xFFB91C1C);
  static const rose50 = Color(0xFFFDECEB);
  static const teal500 = Color(0xFF14B8A6);
  static const teal700 = Color(0xFF0F766E);
  static const teal50 = Color(0xFFF0FDFA);
  static const cyan500 = Color(0xFF06B6D4);
  static const cyan700 = Color(0xFF0E7490);
  static const cyan50 = Color(0xFFECFEFF);
  static const green500 = Color(0xFF22C55E);
  static const green700 = Color(0xFF15803D);
  static const green50 = Color(0xFFF0FDF4);

  // Semantic aliases used across the mobile app.
  static const success = emerald500;
  static const warning = amber500;
  static const danger = rose600;
  static const info = blue700;

  /// Tulong's module colour: the seal's gold (2026-12-02), so it stays apart
  /// from Dokyu's red. Aliases of existing tokens, not new colours.
  static const tulong = gold700;
  static const tulongBright = gold600;
  static const tulongSoft = gold50;

  /// Fully transparent: a surface that lets the backdrop behind it show
  /// (the tab screens over RootShell's glass backdrop).
  static const clear = Color(0x00000000);

  /// Balita photos and videos (2026-10-18): the full-screen viewer's ground,
  /// the scrims over a video's tile and controls, and what is drawn on them.
  static const mediaBackdrop = Color(0xFF000000);
  static const mediaScrim = Color(0x8C000000);
  static const mediaScrimStrong = Color(0xAA000000);
  static const onMedia = Color(0xFFFFFFFF);
  static const onMediaMuted = Color(0x66FFFFFF);
  static const onMediaFaint = Color(0x33FFFFFF);

  static const background = softWhite;
  static const surface = Colors.white;
  static const border = slate100;
  static const textPrimary = navy900;
  static const textBody = slate800;

  /// Secondary text: captions, helper lines, timestamps, metadata.
  ///
  /// Was `slate400`, which is **2.56:1** on white — below WCAG AA's 4.5:1
  /// for text — and was used for ~100 lines of real content. `slate500` is
  /// 4.76:1 on white and 4.55:1 on [background]; the smallest step darker
  /// that passes on both surfaces. See docs/DESIGN_GUIDELINES.md §2.
  static const textMuted = slate500;

  /// Placeholders, disabled labels and purely decorative glyphs only —
  /// never information a citizen has to read (2.56:1 on white).
  static const textDisabled = slate400;
}
