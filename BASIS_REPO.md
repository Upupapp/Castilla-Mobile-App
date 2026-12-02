# Castilla Mobile — basis repo

Copied on 2026-12-02 from **Pilar City Mobile** (`Pilar-Mobile-App`, `main` at `4e824fa`),
working tree only. Pilar was itself copied from Esperanza Mobile (`Upupapp/Esperanza-Mobile`,
`main` at `415520d`) on 2026-12-01; that history is summarised at the end.

## What was carried over, and what was not

- **Copied:** every tracked file at that commit, with the app directory renamed
  `Pilar-Mobile-App/` → `Castilla-Mobile-App/`.
- **Not copied:** the git history. (Pilar's own copy had already left out Esperanza's history,
  which holds real residents' data, and Esperanza's `Reference_forms/`.)
- **Same behaviour as Pilar:** every screen, route and feature, the opening film's timing, the
  status pop-ups, the lived-in demo and the no-backend demo build. Camalig's later Home,
  Balita, Events and Emergency redesign was **not** brought over: this is Pilar's app.

## The Castilla pass (owner, 2026-12-02)

- **Name:** Pilar → Castilla throughout code, tests and docs. Castilla is a **municipality**,
  not a city: "City of Pilar" → "Municipality of Castilla" (Filipino: "Bayan ng Castilla");
  every "City" office became its municipal one, with Esperanza's exact names (Office of the
  Municipal Mayor, Municipal Civil Registrar, MSWDO, MDRRMO, MPDO, Municipal Treasurer...);
  "the City" → "the Municipality"; Filipino "lungsod" → "bayan". "Sorsogon City" (the
  provincial capital) is unchanged. Home-screen name **Castilla**; full product name
  **Castilla Mobile**. Package `castilla_mobile`; Android `ph.gov.castilla.castilla_mobile`;
  iOS `ph.gov.castilla.castillaMobile`. Reference ids `PIL-` → `CAS-` (the eBPCO preset's
  short code). Province and area code are unchanged: Sorsogon, (056).
- **Logo:** the Municipality of Castilla seal, from eBPCO
  (`eBPCO-Mobile-App/ebpco_mobile/assets/images/ebpco_seal.png`, the same file as the
  `gen-eBPCO-lgu-presets/castilla/seal.png` preset). Its surround is already transparent; it
  was cropped to the seal and placed at Pilar's sizes: `assets/images/Logo/castilla-seal.png`
  and `assets/images/castilla-seal.png` (500 px), `tool/placeholder_posters/castilla-seal-source.png`,
  and the launcher-icon sources in `tool/icon/` (84 % of 1024 px). Android, iOS and web icons
  regenerated with `dart run flutter_launcher_icons`. The notification silhouette
  (`android/.../drawable/ic_stat_castilla.xml`) is redrawn: rope ring, the two stars, inner
  circle, mountains, and the dolphin over the waves.
- **Colours:** `lib/theme/app_colors.dart`, from eBPCO's palette (its `app_colors.dart` and the
  preset's `colours`). Token names are unchanged, so "navy" now means Castilla Deep `#5C0B12`
  (headers, navigation, primary text) and "brand" Castilla Red: `brand500` `#C81E2C` (filled
  buttons, 5.7:1 with white), `brand600` `#A5182A`, tints `#FDF6F6` / `#FDECEB`. Gold is the
  seal's: `#CC9A2E`, `#B8860F`, `#8C6210`, and the preset accent `#FFE096`. Success and danger
  take eBPCO's success/danger shades (`emerald500` one step deeper than eBPCO's `#16A34A` so
  white text passes AA). Background is eBPCO's gray-50 `#FAFAFC`, not its `#F4F5F7`, on which
  muted text is 4.40:1. Tulong's module colour is now the seal's gold (it was green), so it
  stays apart from Dokyu's red. Shadows, pop-up scrims, Android launch colour, web theme
  colour, posters and demo documents were remapped to the same palette.
- **Barangays:** Castilla's 34 (PSA, via PhilAtlas, read 2026-12-02), in
  `MockCatalog.barangays` and `DemoIdentity.barangays`. The town proper is one barangay,
  plain "Poblacion" (no "(Pob.)" suffixes). Pilar barangay names in demo data and tests were
  mapped to distinct Castilla ones: Dao (Pob.) → Poblacion (the demo resident's barangay),
  Bayasong → Cumadcad, Abucay → San Isidro, Calongay → Macalaya, Lipason → Libtong,
  Banuyo → Burabod, Binanuahan → Buenavista, Marifosque → Milagrosa, Leona → La Union,
  Pudo → Pandan, Danlog → Dinapa, Putiao → Oras, Lumbang → Miluya, Santa Fe → San Vicente,
  San Jose → Sogoy, San Antonio → San Roque, Del Rosario → Monte Carmelo, Lourdes → Loreto
  (as a barangay only; "Lourdes" the demo person's name is kept). San Rafael and Salvacion
  exist in both towns.
- **Map home point:** 12.955 N, 123.876 E (owner, 2026-12-02). Demo
  evacuation centres were laid out north of town, inland and away from Sorsogon Bay; demo
  incident pins moved with the home point.
- **Directory and hotlines:** Pilar's real agency numbers and emails (from lgu-pilarsor.ph)
  were removed. Real Sorsogon numbers come from PIA Sorsogon's hotline post (about April 2025,
  facebook.com/PIAsorsogon/posts/986085610278702, owner 2026-12-02), a repost of the provincial
  DRRM office's list. Emergency hotlines: 911; Castilla MDRRMO 0998 520 5452 (also on Sorsogon
  State University's 2024-11-16 advisory); BFP Sorsogon 0909 456 7636 (also on sorsogon.gov.ph);
  Philippine Coast Guard Sorsogon 0909 114 1877; Red Cross 143 and its Sorsogon chapter
  0920 225 9111. The post's police number is Sorsogon City's station, so it is not used. In the
  directory the MDRRMO has its real line and SORECO II's Castilla-area line (0919 077 5337) is
  listed; the other Municipal Hall offices and national agencies keep non-dialable stand-ins,
  `(056) 000-01xx` / `000-02xx`. No official is named.
- **Demo content:** Castilla is coastal (Sorsogon Bay), so Pilar's fishing-town stories stay.
  "Castilla Port" (Pilar has a port; Castilla has none we know of) became "Sorsogon Bay
  shoreline, Poblacion"; the demo barangay's profile now describes the town proper.

## Pictures

- **The Castilla Town Hall photo** (night, the photo the eBPCO app uses,
  `castilla_town_hall.jpg` there) replaces Pilar's Municipal Hall photo, which carried
  "PILAR MUNICIPAL HALL" on its face: sign-in (`municipal_hall.jpg`), Home's directory card
  (`castilla_town_hall.jpg`), the unused `rectangle_cityhall.jpg`, and welcome page 1
  (`welcome/page_1_bg.jpg`, a closer crop). The preset's `photo.jpg` was **not** used: it is a
  watermarked stock skyline of another country's city, not Castilla.
- **Welcome pages 2–3, every demo photo (Balita posts, events, banners) and the profile
  pictures** were AI-generated for Castilla on 2026-12-03 (owner), replacing Pilar's:
  rural and coastal Bicol scenes, synthetic people, no text, logos or seals. The three
  seeded accounts now have portraits at their ages instead of initials avatars. See
  `assets/images/demo/README.md`.
- **Pop-ups** (status, birthday, occasion greetings) use the redesign's card since
  2026-12-03: a Castilla Deep band with the gold weave and edge holding the picture, the
  words on white, the Castilla Deep primary button (`lib/widgets/popup_card.dart`).
- **No serif** (owner, 2026-12-03): every heading is Inter; Lora is no longer bundled.
- **Posters** (`Home_Banner.png`, the five tab promos, the five event posters) regenerated from
  the Castilla seal and palette (`tool/placeholder_posters/`). The three initials avatars are
  redrawn in Castilla Deep, and the demo documents (`assets/demo_files/`) regenerated with
  "Municipality of Castilla" headers (`tool/demo_documents/`).
- **The opening film** keeps Pilar's sea, wave, rice and palm (the sea and palm are on
  Castilla's seal too), now with the name "BAYAN NG CASTILLA" and the tagline
  "PROGRESIBONG CASTILLA", the town's banner slogan (owner, 2026-12-02). The posters' footer
  reads "Tara na sa Progresibong Castilla!". Pilar's town map was traced
  from Pilar's outline, so it and its asset files are removed: restore a map scene only with a
  verified outline of Castilla. The water keeps its own blues (`OpeningColors`): it is the bay,
  not the interface.

## Deliberately left pointing at Esperanza

These are real upstream services and repositories, not branding:

- The API default (`lib/services/api_client.dart`). The app runs on the in-app demo backend
  unless built with `--dart-define=API_BASE_URL=...`.
- References to `esperanza-backend`, `esperanza-website` and `Esperanza-Web-Platform-frontend`.

## Still to confirm before a release

- Every hotline number with its office (the PIA post is a 2025 repost, not the offices
  themselves). Other sources give the MDRRMO two more numbers, 0920 518 3591 (SorSU) and
  possibly 0928 949 6045 (sorsogon.gov.ph): ask which to list.
- PNP Castilla's own line, and the Municipal Hall offices' numbers and trunkline.
- `verifyBase` (`lib/demo/demo_identity.dart`) now points at `castillasorsogon.gov.ph/verify`,
  the LGU's site (from the eBPCO preset), where no verify page exists yet.
- The bundled privacy policy is the old app's text renamed: Castilla must publish its own,
  with its Data Protection Officer's contact.

## Inherited from Pilar (2026-12-01 to 2026-12-02)

The opening film, the status pop-ups, the lived-in demo (about eleven months of history), the
demo account ("Try the demo account" on Sign In) and the no-backend demo build all came across
unchanged in behaviour; see `Castilla-Mobile-App/lib/demo/README.md`. From Camalig: the push
gate's fallback to `dart analyze --fatal-infos` when `flutter analyze` crashes on a non-ASCII
path (`scripts/check.sh`).

Verified 2026-12-02: `dart analyze` no issues; `flutter test` 1260 passed.
