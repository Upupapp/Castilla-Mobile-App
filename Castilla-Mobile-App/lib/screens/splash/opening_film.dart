import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/opening_colors.dart';
import '../../widgets/seal_badge.dart';

/// Castilla's opening film, "Takipsilim" (twilight; owner's choice of the
/// four directions on the design canvas, 2026-12-02), played by
/// [SplashScreen] before the welcome pages.
///
/// One continuous, realistic shot of Sorsogon Bay at sunset, drawn for a
/// 360 x 760 phone and scaled to cover any screen:
///
/// * 0 - 1.5 s: a drop of spring water breaks the bay as the dusk lifts; the
///   sun sits low over the water between the mainland (its wooded hill, a
///   spring and the river it feeds) and Malawmawan Island.
/// * 0.95 - 2.1 s: fish leap from the bay: Castilla's fresh seafood.
/// * 1.7 - 4.1 s: a banca sails across close by, carrying the town's harvest:
///   coconuts for copra, bundles of abaca, a basket of camote.
/// * 2.5 - 3.65 s: the sun lifts into the place where the seal opens and stays
///   behind it as its halo; the scene deepens into twilight (3.3 - 4.3 s), so
///   the name reads on its own.
/// * 4.0 - 5.0 s: the seal lifts, a gold flare draws the tagline's rules and
///   the name rises.
/// * 5.3 - 6.3 s: the camera pulls back; the welcome pages follow, the seal
///   flying into their header.
///
/// The sky, land and sea are one fragment shader (shaders/opening_scene.frag);
/// where shaders cannot load, the sea is a still gradient. The drop, the fish,
/// the banca and the light are painted here. The seal is a widget, the welcome
/// pages' [SealBadge], so it can fly into their header when the film hands
/// over. The artwork's colours are [OpeningColors]: they belong to the film,
/// not to the interface.
class OpeningFilm extends StatefulWidget {
  const OpeningFilm({super.key, required this.time});

  /// Seconds into the film. Past [end] only the sea keeps moving.
  final double time;

  /// The film's length: the name and tagline are fully in.
  static const end = 6.4;

  /// The name over the sea.
  static const title = 'MUNICIPALITY OF CASTILLA';
  static const tagline = 'PROGRESSIVE CASTILLA';

  /// Starts loading the shaders and artwork, so the first frames have them.
  static Future<void> preload() => _FilmAssets.load();

  @override
  State<OpeningFilm> createState() => _OpeningFilmState();
}

class _OpeningFilmState extends State<OpeningFilm> {
  @override
  void initState() {
    super.initState();
    if (!_FilmAssets.ready) {
      unawaited(_FilmAssets.load().then((_) {
        if (mounted) setState(() {});
      }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.time;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final scale = math.max(size.width / _w, size.height / _h);
        final offset = Offset((size.width - _w * scale) / 2, (size.height - _h * scale) / 2);
        Widget design(Widget child) => Positioned(
          left: offset.dx,
          top: offset.dy,
          width: _w * scale,
          height: _h * scale,
          child: FittedBox(fit: BoxFit.fill, child: SizedBox(width: _w, height: _h, child: child)),
        );

        final seal = _SealGeom.at(t);
        final k = _zoom(t);
        final sealCy = _cy + k * (seal.y - _cy);
        final sealR = seal.r * k;

        final tp = _oC(_seg(t, 4.15, 4.7));
        final gp = _oC(_seg(t, 4.3, 4.85));

        // The camera pulls back after the name is in: the scene shader widens
        // its view, and everything drawn over it shrinks about the same point.
        final cam = _camera(t);
        final pivot = offset + const Offset(180, 380) * scale;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _SeaPainter(t, scale, offset)),
            Transform(
              transform: Matrix4.identity()
                ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
                ..scaleByDouble(1 / cam, 1 / cam, 1, 1)
                ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1),
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
            design(CustomPaint(painter: _ShorePainter(t))),
            design(CustomPaint(painter: _FilmPainter(t))),
            design(
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: _cx - sealR,
                    top: sealCy - sealR,
                    width: sealR * 2,
                    height: sealR * 2,
                    child: Opacity(
                      opacity: seal.a,
                      alwaysIncludeSemantics: true,
                      child: ClipPath(
                        clipper: _RippleClipper(seal.rr, t),
                        child: Hero(
                          tag: castillaSealHeroTag,
                          flightShuttleBuilder: sealFlightShuttle,
                          child: SealBadge(semanticLabel: 'Official seal of the Municipality of Castilla'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            design(CustomPaint(painter: _LightPainter(t))),
            design(
              Stack(
                children: [
                  Positioned(
                    left: 15,
                    width: _w - 30,
                    top: 432 + 14 * (1 - tp),
                    child: Opacity(
                      opacity: tp,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          OpeningFilm.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.openingTitle.copyWith(
                            color: AppColors.surface,
                            shadows: [
                              Shadow(color: OpeningColors.textShadow.withValues(alpha: 0.55), blurRadius: 12, offset: const Offset(0, 2)),
                              Shadow(color: OpeningColors.textShadow.withValues(alpha: 0.35), blurRadius: 3, offset: const Offset(0, 1)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    width: _w,
                    top: 474 + 12 * (1 - gp),
                    child: Opacity(
                      opacity: gp,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Rule(grow: gp, from: Alignment.centerRight),
                          const SizedBox(width: 10),
                          // Shrinks rather than overflows at a large text size.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                OpeningFilm.tagline,
                                style: AppTypography.openingTagline.copyWith(
                                  color: AppColors.gold300,
                                  fontWeight: FontWeight.w600,
                                  shadows: [Shadow(color: OpeningColors.textShadow.withValues(alpha: 0.7), blurRadius: 8, offset: const Offset(0, 1))],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _Rule(grow: gp, from: Alignment.centerLeft),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The camera's pull-back (5.3 - 6.3 s): how much wider the view is.
double _camera(double t) => 1 + .5 * _ioC(_seg(t, 5.3, 6.3));

/// Where the sun is, and how big: it clears the horizon, then (2.5 - 3.2 s)
/// climbs to where the seal opens and stays behind it.
double _sunUp(double t) => _ioC(_seg(t, 2.5, 3.2));
double _sunY(double t) => _lerp(_lerp(_hor + 30, _hor - 30, _oC(_seg(t, .3, 2.4))), _cy, _sunUp(t));
double _sunR(double t) => _lerp(19, 30, _sunUp(t));

/// One of the gold rules either side of the tagline, drawn out from the text.
class _Rule extends StatelessWidget {
  const _Rule({required this.grow, required this.from});

  final double grow;
  final Alignment from;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scaleX: grow,
    alignment: from,
    child: Container(width: 26, height: 1.5, color: AppColors.gold300),
  );
}

// ---------------------------------------------------------------------------
// The film's clock: timings and easings.

const _w = 360.0, _h = 760.0;
const _hor = 440.0, _imp = 488.0, _cx = 180.0, _cy = 330.0;

double _cl(double x) => x.clamp(0.0, 1.0);
double _seg(double t, double a, double b) => _cl((t - a) / (b - a));
double _lerp(double a, double b, double p) => a + (b - a) * p;
double _oC(double p) => 1 - math.pow(1 - p, 3).toDouble();
double _oQ(double p) => 1 - math.pow(1 - p, 5).toDouble();
double _ioC(double p) => p < .5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3) / 2;
double _iQ(double p) => p * p;

/// The whole scene breathes in, very slightly, and back by 4.2 s.
double _zoom(double t) => 1 + .045 * math.sin(math.pi * _seg(t, 0, 4.2));

/// Zooms [canvas] about the scene's centre, as the whole film does.
void _zoomed(Canvas canvas, double t) {
  final k = _zoom(t);
  canvas.translate(_cx, _cy);
  canvas.scale(k);
  canvas.translate(-_cx, -_cy);
}

/// The seal's centre height, radius, how far its ripple has opened, and
/// opacity, at [t].
class _SealGeom {
  const _SealGeom(this.y, this.r, this.rr, this.a);

  factory _SealGeom.at(double t) {
    final u = _ioC(_seg(t, 4.0, 4.6));
    final s = .92 + .08 * _oQ(_seg(t, 3.0, 3.9));
    return _SealGeom(_cy - 40 * u, 115 * s, _oC(_seg(t, 3.0, 3.65)), _seg(t, 3.0, 3.1));
  }

  final double y, r, rr, a;
}

/// Seeded randomness, so the drop's crown and the fish's spray fall the same
/// way every time.
class _Rnd {
  int _seed = 7;
  double next() {
    _seed = _seed * 16807 % 2147483647;
    return _seed / 2147483647;
  }
}

class _Crown {
  const _Crown(this.vx, this.vy, this.r);
  final double vx, vy, r;
}

/// The drop's crown of droplets; the same throw serves each fish's splash.
final List<_Crown> _crown = () {
  final rnd = _Rnd();
  return [
    for (var i = 0; i < 9; i++)
      _Crown((-1 + 2 * i / 8) * 62 * (.7 + rnd.next() * .5), -(70 + rnd.next() * 60), 1 + rnd.next() * 1.1),
  ];
}();

// ---------------------------------------------------------------------------
// The sea shader, loaded once.

class _FilmAssets {
  static ui.FragmentProgram? sea;
  static bool ready = false;
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      sea = await ui.FragmentProgram.fromAsset('shaders/opening_scene.frag');
    } catch (_) {
      // The still sea stands in.
    }
    ready = true;
  }
}

// ---------------------------------------------------------------------------
// The sea: a shader over the whole screen, mapped onto the design space.

class _SeaPainter extends CustomPainter {
  _SeaPainter(this.t, this.scale, this.offset);

  final double t, scale;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final a = _seg(t, 0, .8);
    final program = _FilmAssets.sea;
    if (program != null) {
      final shader = program.fragmentShader()
        ..setFloat(0, t)
        ..setFloat(1, a)
        ..setFloat(2, _hor)
        ..setFloat(3, _sunY(t))
        ..setFloat(4, _sunR(t))
        ..setFloat(5, _camera(t))
        ..setFloat(6, _oC(_seg(t, .15, .95)) * (1 - _seg(t, 3.0, 3.6)))
        ..setFloat(7, _oC(_seg(t, .45, 1.4)))
        ..setFloat(8, scale)
        ..setFloat(9, offset.dx)
        ..setFloat(10, offset.dy)
        ..setFloat(11, _oC(_seg(t, 0, 1.5)))
        ..setFloat(12, _ioC(_seg(t, 3.3, 4.3)));
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
      return;
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = OpeningColors.navy);
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
    canvas.drawRect(
      const Rect.fromLTRB(-2000, _hor, 2360, 2000),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, _hor), const Offset(0, _h), [
          OpeningColors.seaFallbackTop.withValues(alpha: a),
          OpeningColors.seaFallbackDeep.withValues(alpha: a),
        ]),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SeaPainter old) => old.t != t || old.scale != scale || old.offset != offset;
}

// ---------------------------------------------------------------------------
// The shore at dawn: the sun, its path on the water, Malawmawan Island, and
// the mainland's spring and river.

Color _cloud(double a) => OpeningColors.cloud.withValues(alpha: _cl(a));

class _ShorePainter extends CustomPainter {
  _ShorePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final shore = _oC(_seg(t, .15, .95)) * (1 - _seg(t, 3.0, 3.6));
    if (shore <= 0) return;
    canvas.save();
    _zoomed(canvas, t);
    // The spring welling up at the river's source.
    final spring = _seg(t, .45, .8) * shore;
    for (var j = 0; j < 3 && spring > 0; j++) {
      final p = (t * 1.1 + j / 3) % 1;
      canvas.save();
      canvas.translate(34, 404);
      canvas.scale(1, .45);
      canvas.drawCircle(
        Offset.zero,
        1.5 + 5 * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = _cloud((1 - p) * .6 * spring),
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShorePainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// The foreground: the drop, the fish, and the harvest.

/// One fish's leap: out of the water at [x0], back in at [x1].
typedef _Leap = ({double start, double dur, double x0, double x1, double base, double peak, double len});

const List<_Leap> _leaps = [
  (start: .95, dur: .62, x0: 58, x1: 146, base: 512, peak: 456, len: 24),
  (start: 1.25, dur: .58, x0: 306, x1: 226, base: 540, peak: 482, len: 20),
  (start: 1.55, dur: .5, x0: 112, x1: 168, base: 572, peak: 528, len: 16),
];

class _FilmPainter extends CustomPainter {
  _FilmPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _zoomed(canvas, t);
    _drop(canvas);
    for (final leap in _leaps) {
      _fish(canvas, leap);
    }
    _banca(canvas);
    canvas.restore();
  }

  /// A banca sails across the bay with the town's harvest aboard: a bundle
  /// of abaca, coconuts for copra and a basket of camote. Close to the
  /// viewer and backlit by the rising sun; it crosses the whole frame.
  void _banca(Canvas canvas) {
    final u = (t - 1.7) / 2.4;
    if (u <= 0 || u >= 1) return;
    final x = _lerp(500, -150, u);
    const y = 606.0;
    final bob = math.sin(t * 2.6) * 1.8;
    final roll = math.sin(t * 2.1 + .6) * .022;

    // Its shadow on the water, and the wake spreading behind it.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x + 6, y + 9), width: 210, height: 14),
      Paint()
        ..color = OpeningColors.boatShadow.withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    final rnd = math.Random(3);
    for (var k = 0; k < 42; k++) {
      final back = 70 + rnd.nextDouble() * 170;
      final spread = (back - 60) * .11 * (rnd.nextBool() ? 1 : -1);
      final age = (back - 70) / 170;
      final wob = math.sin(t * 4 + k) * 1.5;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + back, y + 8 + spread + wob), width: 6 + rnd.nextDouble() * 14, height: 1.2 + rnd.nextDouble() * 1.4),
        Paint()..color = _cloud(.5 * (1 - age) * (.4 + rnd.nextDouble() * .6)),
      );
    }

    // The reflection: the boat upside down, broken into wavering strips.
    for (var i = 0; i < 9; i++) {
      final top = y + 9 + i * 5.0;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x - 140, top, 280, 5));
      canvas.translate(x + math.sin(t * 3 + i * 1.3) * (1.5 + i * .5), y + 9);
      canvas.scale(1, -.55);
      _boatBody(canvas, alpha: .22 - i * .018, reflection: true);
      canvas.restore();
    }

    canvas.save();
    canvas.translate(x, y + bob);
    canvas.rotate(roll);
    _boatBody(canvas, alpha: 1, reflection: false);
    canvas.restore();

    // Spray thrown off the bow.
    for (var k = 0; k < 10; k++) {
      final ph = (t * 2.2 + k * .1) % 1;
      canvas.drawCircle(
        Offset(x - 104 - ph * 10 + k * 1.5, y + 4 - math.sin(ph * math.pi) * (4 + k % 3)),
        .8 + (k % 3) * .4,
        Paint()..color = _cloud((1 - ph) * .7),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x - 98, y + 9), width: 26, height: 4),
      Paint()
        ..color = _cloud(.75)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
  }

  /// The banca in its own frame: waterline at y = 8, bow to the left.
  void _boatBody(Canvas canvas, {required double alpha, required bool reflection}) {
    Color c(Color color, [double a = 1]) => color.withValues(alpha: a * alpha);
    final flutter = reflection ? 0.0 : math.sin(t * 4.2) * 1.4;

    // The far outrigger float, half hidden behind the hull.
    canvas.drawLine(const Offset(-96, -2), const Offset(92, -2), Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = c(OpeningColors.bambooFar, .8));

    // Mast, boom and sail.
    canvas.drawLine(const Offset(-6, -10), const Offset(-4, -112), Paint()
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = c(OpeningColors.mastWood));
    final sail = Path()
      ..moveTo(-3, -108)
      ..cubicTo(16 + flutter, -92, 40 + flutter, -60, 58 + flutter, -22)
      ..lineTo(-1, -20)
      ..close();
    canvas.drawPath(
      sail,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(-3, -108), const Offset(50, -20), [
          c(OpeningColors.sailLit),
          c(OpeningColors.sail),
          c(OpeningColors.sailShade),
        ], const [0, .45, 1]),
    );
    if (!reflection) {
      // Sunlight glowing through the canvas, its seams and a patch.
      canvas.save();
      canvas.clipPath(sail);
      canvas.drawCircle(
        const Offset(-10, -70),
        60,
        Paint()
          ..shader = ui.Gradient.radial(const Offset(-10, -70), 60, [
            OpeningColors.sailGlow.withValues(alpha: .45),
            OpeningColors.sailGlow.withValues(alpha: 0),
          ]),
      );
      final seam = Paint()
        ..strokeWidth = .7
        ..color = OpeningColors.sailSeam.withValues(alpha: .35);
      for (var k = 1; k < 6; k++) {
        final yy = -108 + k * 15.0;
        canvas.drawLine(Offset(-4, yy), Offset(60, yy + 9), seam);
      }
      canvas.restore();
    }
    // Boom and rigging.
    canvas.drawLine(Offset(-6, -21), Offset(60 + flutter, -23), Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = c(OpeningColors.mastWood));
    final rope = Paint()
      ..strokeWidth = .6
      ..color = c(OpeningColors.rope, .8);
    canvas.drawLine(const Offset(-4, -110), const Offset(-82, -14), rope);
    canvas.drawLine(const Offset(-4, -110), const Offset(78, -12), rope);

    // The cargo, piled amidships.
    for (final (o, r, green) in const [
      (Offset(-58, -17), 6.2, true),
      (Offset(-47, -18), 6.6, false),
      (Offset(-52, -26), 6.0, true),
      (Offset(-40, -17), 5.8, true),
    ]) {
      canvas.drawCircle(
        o,
        r,
        Paint()
          ..shader = ui.Gradient.radial(o - Offset(r * .35, r * .4), r * 1.3, [
            c(green ? OpeningColors.coconutLit : OpeningColors.coconutDryLit),
            c(green ? OpeningColors.coconutShade : OpeningColors.coconutDryShade),
          ]),
      );
    }
    // Abaca: pale bundles of fibre, tied.
    for (final (x0, w) in const [(-30.0, 20.0), (-12.0, 18.0)]) {
      final r = Rect.fromLTWH(x0, -27, w, 13);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(4)),
        Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [c(OpeningColors.abacaBundleLit), c(OpeningColors.abacaBundleShade)]),
      );
      final strand = Paint()
        ..strokeWidth = .5
        ..color = c(OpeningColors.abacaStrand, .6);
      for (var k = 1; k < 5; k++) {
        canvas.drawLine(Offset(x0 + 1, -27 + k * 2.6), Offset(x0 + w - 1, -27.5 + k * 2.6), strand);
      }
      canvas.drawLine(Offset(x0 + w * .5, -27), Offset(x0 + w * .5, -14), Paint()
        ..strokeWidth = 1.6
        ..color = c(OpeningColors.abacaTie));
    }
    // A woven basket of camote.
    for (final (o, w) in const [(Offset(20, -27), 9.0), (Offset(28, -28), 8.0), (Offset(24, -31), 7.0)]) {
      canvas.drawOval(Rect.fromCenter(center: o, width: w * 1.5, height: w), Paint()..color = c(OpeningColors.camote));
    }
    final basket = Path()
      ..moveTo(12, -27)
      ..lineTo(38, -27)
      ..lineTo(35, -14)
      ..lineTo(15, -14)
      ..close();
    canvas.drawPath(basket, Paint()..shader = ui.Gradient.linear(const Offset(0, -27), const Offset(0, -14), [c(OpeningColors.basketLit), c(OpeningColors.basketShade)]));
    final weave = Paint()
      ..strokeWidth = .55
      ..color = c(OpeningColors.basketWeave, .7);
    for (var k = 0; k < 4; k++) {
      canvas.drawLine(Offset(12.5 + k * .4, -24 + k * 3), Offset(37.5 - k * .4, -24 + k * 3), weave);
    }
    for (var k = 0; k < 7; k++) {
      canvas.drawLine(Offset(15 + k * 3.4, -27), Offset(16.5 + k * 3, -14), weave);
    }

    // The hull: long and narrow, sweeping up to a point at each end.
    final hull = Path()
      ..moveTo(-112, -24)
      ..quadraticBezierTo(-98, -12, -76, -13)
      ..lineTo(80, -13)
      ..quadraticBezierTo(98, -13, 108, -22)
      ..quadraticBezierTo(102, -2, 84, 6)
      ..quadraticBezierTo(0, 12, -86, 6)
      ..quadraticBezierTo(-104, -2, -112, -24)
      ..close();
    canvas.drawPath(
      hull,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -14), const Offset(0, 10), [
          c(OpeningColors.hullLit),
          c(OpeningColors.hullMid),
          c(OpeningColors.hullShade),
        ], const [0, .45, 1]),
    );
    canvas.save();
    canvas.clipPath(hull);
    // A dark band at the waterline, and the planking.
    canvas.drawRect(const Rect.fromLTRB(-120, 2, 120, 14), Paint()..color = c(OpeningColors.hullWaterline, .85));
    canvas.drawRect(
      const Rect.fromLTRB(-120, -14, 120, 3),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(-110, 0), const Offset(110, 0), [
          c(OpeningColors.sunsetWarm, .22),
          c(OpeningColors.sunsetWarm, .05),
          c(OpeningColors.hullGrime, .12),
        ], const [0, .5, 1]),
    );
    final grime = math.Random(11);
    for (var k = 0; k < 26; k++) {
      final gx = -100 + grime.nextDouble() * 200, gy = -4 + grime.nextDouble() * 6;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(gx, gy), width: 4 + grime.nextDouble() * 10, height: 1 + grime.nextDouble() * 2.5),
        Paint()..color = c(OpeningColors.hullGrime, .08 + grime.nextDouble() * .1),
      );
    }
    final plank = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = c(OpeningColors.hullPlank, .55);
    for (final dy in const [-6.0, -1.0]) {
      canvas.drawPath(Path()..moveTo(-108, dy - 8)..quadraticBezierTo(0, dy + 4, 106, dy - 8), plank);
    }
    canvas.restore();
    // Trim along the gunwale, and the sun along the bow's edge.
    canvas.drawPath(
      Path()
        ..moveTo(-110, -22)
        ..quadraticBezierTo(-97, -11, -76, -11)
        ..lineTo(80, -11)
        ..quadraticBezierTo(97, -11, 106, -20),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = c(OpeningColors.hullTrim),
    );
    if (!reflection) {
      canvas.drawPath(
        Path()
          ..moveTo(-112, -24)
          ..quadraticBezierTo(-98, -12, -76, -13)
          ..lineTo(80, -13)
          ..quadraticBezierTo(98, -13, 108, -22),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9
          ..color = OpeningColors.rimLight.withValues(alpha: .9),
      );
    }

    // The near outrigger: bamboo arms arching out to a jointed float.
    final arm = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6
      ..color = c(OpeningColors.bamboo);
    for (final ax in const [-52.0, 46.0]) {
      canvas.drawPath(Path()..moveTo(ax + 2, -12)..cubicTo(ax - 2, -21, ax - 12, -17, ax - 15, 9), arm);
    }
    final float = Paint()
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(const Offset(0, 8), const Offset(0, 13), [c(OpeningColors.bambooLit), c(OpeningColors.bamboo)]);
    canvas.drawLine(const Offset(-104, 9.5), const Offset(98, 9.5), float);
    final node = Paint()
      ..strokeWidth = .9
      ..color = c(OpeningColors.bambooNode);
    for (var k = 0; k < 9; k++) {
      final nx = -96.0 + k * 23;
      canvas.drawLine(Offset(nx, 7.8), Offset(nx, 11.2), node);
    }
    if (!reflection) {
      // Water lapping along the float.
      for (var k = 0; k < 14; k++) {
        final fx = -100.0 + k * 14.5 + math.sin(t * 3 + k) * 2;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(fx, 11.6), width: 9, height: 1.6),
          Paint()..color = _cloud(.45 + .2 * math.sin(t * 5 + k * 1.7)),
        );
      }
    }
  }

  /// A drop of Castilla's spring water falls and breaks the bay.
  void _drop(Canvas canvas) {
    if (t < .5) {
      final f = _iQ(_seg(t, .12, .5)), y = _lerp(70, _imp - 6, f), a = _seg(t, .04, .14);
      // Its reflection rises to meet it.
      final ry = _imp + (_imp - y) * .32, ra = a * .5 * f;
      canvas.save();
      canvas.translate(_cx + math.sin(t * 30) * .6, ry);
      canvas.scale(1, -.55);
      _dropShape(canvas, ra);
      canvas.restore();
      canvas.drawRect(
        Rect.fromLTWH(_cx - .6, y - 30 * f, 1.2, 30 * f),
        Paint()..shader = ui.Gradient.linear(Offset(0, y - 30), Offset(0, y), [_cloud(0), _cloud(.3 * a)]),
      );
      canvas.save();
      canvas.translate(_cx, y);
      canvas.scale(1, 1 + .3 * f);
      _dropShape(canvas, a);
      canvas.restore();
      return;
    }
    final fl = _seg(t, .5, .9);
    if (fl < 1) {
      canvas.save();
      canvas.translate(_cx, _imp);
      canvas.scale(1, .24);
      canvas.drawCircle(
        Offset.zero,
        46,
        Paint()..shader = ui.Gradient.radial(Offset.zero, 46, [_cloud(math.sin(math.pi * fl) * .6), _cloud(0)]),
      );
      canvas.restore();
    }
    _crownAt(canvas, const Offset(_cx, _imp), t - .5, 1);
    final j = _seg(t, .58, .95);
    if (j > 0 && j < 1) {
      canvas.save();
      canvas.translate(_cx, _imp - 40 * math.sin(math.pi * j));
      canvas.scale(.45);
      _dropShape(canvas, 1 - j * .5);
      canvas.restore();
    }
  }

  /// Droplets thrown up where something breaks the water, [age] seconds ago.
  void _crownAt(Canvas canvas, Offset at, double age, double size) {
    if (age < 0 || age >= .55) return;
    final paint = Paint()..color = _cloud(.9 * (1 - age / .55));
    for (final c in _crown) {
      final y = at.dy + c.vy * size * age + 230 * age * age;
      if (y > at.dy + 1) continue;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(at.dx + c.vx * size * age, y), width: c.r * 2 * size, height: c.r * 2.6 * size),
        paint,
      );
    }
  }

  void _dropShape(Canvas canvas, double alpha) {
    if (alpha <= 0) return;
    final path = Path()
      ..moveTo(0, -12)
      ..cubicTo(3, -6, 6.5, -1, 6.5, 3)
      ..arcTo(Rect.fromCircle(center: const Offset(0, 3), radius: 6.5), 0, math.pi, false)
      ..cubicTo(-6.5, -1, -3, -6, 0, -12)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(0, 2),
          8,
          [
            OpeningColors.blue.withValues(alpha: .25 * alpha),
            OpeningColors.dropLight.withValues(alpha: .55 * alpha),
            _cloud(.95 * alpha),
          ],
          const [0, .7, 1],
          TileMode.clamp,
          null,
          const Offset(-1, 3),
          1,
        ),
    );
    canvas.save();
    canvas.translate(-2.2, 1);
    canvas.rotate(-.4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 2.6, height: 4),
      Paint()..color = AppColors.surface.withValues(alpha: .95 * alpha),
    );
    canvas.restore();
  }

  /// A fish leaps from the bay in an arc and dives back in.
  void _fish(Canvas canvas, _Leap l) {
    final fade = 1 - _seg(t, 2.6, 3.0);
    if (fade <= 0) return;
    // Rings where it leaves the water and where it returns.
    for (final (x, at) in [(l.x0, l.start), (l.x1, l.start + l.dur)]) {
      final age = t - at;
      if (age < 0 || age > .9) continue;
      for (final lag in const [0.0, .18]) {
        final p = _cl((age - lag) / .72);
        if (p <= 0 || p >= 1) continue;
        canvas.save();
        canvas.translate(x, l.base);
        canvas.scale(1, .26);
        canvas.drawCircle(
          Offset.zero,
          5 + l.len * 1.3 * _oC(p),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 * (1 - p) + .4
            ..color = _cloud((1 - p) * .35 * fade),
        );
        canvas.restore();
      }
      _crownAt(canvas, Offset(x, l.base), age, l.len / 46);
    }

    final p = (t - l.start) / l.dur;
    if (p <= 0 || p >= 1) return;
    final x = _lerp(l.x0, l.x1, p);
    final y = l.base - (l.base - l.peak) * 4 * p * (1 - p);
    final dx = l.x1 - l.x0, dy = -(l.base - l.peak) * 4 * (1 - 2 * p);
    final left = dx < 0;
    canvas.save();
    // Below the waterline the fish is hidden.
    canvas.clipRect(Rect.fromLTRB(-200, -200, _w + 200, l.base));
    canvas.translate(x, y);
    canvas.rotate(math.atan2(dy, dx));
    if (left) canvas.scale(1, -1);
    _fishShape(canvas, l.len, fade);
    canvas.restore();
  }

  void _fishShape(Canvas canvas, double len, double alpha) {
    final L = len;
    final wag = math.sin(t * 28) * .12;
    // Tail, swishing.
    canvas.save();
    canvas.translate(-L * .34, 0);
    canvas.rotate(wag);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(-L * .24, -L * .17)
        ..quadraticBezierTo(-L * .16, 0, -L * .24, L * .17)
        ..close(),
      Paint()..color = OpeningColors.fishFin.withValues(alpha: alpha),
    );
    canvas.restore();
    // Dorsal fin.
    canvas.drawPath(
      Path()
        ..moveTo(L * .12, -L * .15)
        ..quadraticBezierTo(-L * .02, -L * .3, -L * .14, -L * .13)
        ..close(),
      Paint()..color = OpeningColors.fishFin.withValues(alpha: alpha),
    );
    // Body: blue back into a silver belly.
    final body = Path()
      ..moveTo(L * .5, 0)
      ..cubicTo(L * .36, -L * .2, -L * .2, -L * .2, -L * .38, 0)
      ..cubicTo(-L * .2, L * .17, L * .36, L * .17, L * .5, 0)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, -L * .16), Offset(0, L * .14), [
          OpeningColors.fishBack.withValues(alpha: alpha),
          OpeningColors.fishFin.withValues(alpha: alpha),
          _cloud(alpha),
        ], const [0, .45, 1]),
    );
    // A glint along its side, its gill, and its eye.
    canvas.drawPath(
      Path()
        ..moveTo(L * .3, -L * .06)
        ..quadraticBezierTo(0, -L * .11, -L * .26, -L * .03),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..strokeCap = StrokeCap.round
        ..color = _cloud(.85 * alpha),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(L * .3, 0), radius: L * .11),
      math.pi * .65,
      math.pi * .7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7
        ..color = OpeningColors.fishBack.withValues(alpha: .6 * alpha),
    );
    canvas.drawCircle(Offset(L * .38, -L * .035), L * .04, Paint()..color = OpeningColors.shade.withValues(alpha: alpha));
    canvas.drawCircle(Offset(L * .39, -L * .045), L * .014, Paint()..color = _cloud(alpha));
  }

  @override
  bool shouldRepaint(_FilmPainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// Over the seal: its sweep of light and ripple rings, and the gold flare.

class _LightPainter extends CustomPainter {
  _LightPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final seal = _SealGeom.at(t);
    final k = _zoom(t);
    canvas.save();
    canvas.translate(_cx, _cy);
    canvas.scale(k);
    canvas.translate(-_cx, -_cy);
    final centre = Offset(_cx, seal.y);
    final r = seal.r;

    final sw = _seg(t, 3.6, 4.15);
    if (sw > 0 && sw < 1) {
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: centre, radius: r)));
      final bx = _lerp(-1.4, 1.4, _ioC(sw)) * r;
      canvas.drawRect(
        Rect.fromCircle(center: centre, radius: r),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            Offset(_cx + bx - 40, seal.y - 20),
            Offset(_cx + bx + 40, seal.y + 20),
            [_cloud(0), _cloud(.5), _cloud(0)],
            const [0, .5, 1],
          ),
      );
      canvas.restore();
    }

    for (final (start, blue) in const [(3.0, false), (3.16, true), (4.05, false)]) {
      final p = _seg(t, start, start + 1.0);
      if (p <= 0 || p >= 1) continue;
      final late = start > 4;
      final color = blue ? OpeningColors.blue : OpeningColors.cloud;
      canvas.drawCircle(
        centre,
        r * (late ? 1 : seal.rr) + 70 * _oC(p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - p) + .5
          ..color = color.withValues(alpha: (1 - p) * (late ? .3 : .5)),
      );
    }
    canvas.restore();

    final p = _seg(t, 3.75, 4.35);
    if (p > 0 && p < 1) {
      final a = math.sin(math.pi * p);
      canvas.save();
      canvas.translate(_cx, 481);
      canvas.scale(_oC(p) * 180, 7);
      canvas.drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, 1, [
            OpeningColors.flareCore.withValues(alpha: .95 * a),
            OpeningColors.gold.withValues(alpha: .85 * a),
            OpeningColors.gold.withValues(alpha: .22 * a),
            OpeningColors.gold.withValues(alpha: 0),
          ], const [0, .15, .5, 1]),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.t != t;
}

/// The seal opens as a ripple: a wavering circle growing to its full size.
class _RippleClipper extends CustomClipper<Path> {
  _RippleClipper(this.rr, this.t);

  final double rr, t;

  @override
  Path getClip(Size size) {
    if (rr >= 1) return Path()..addRect((Offset.zero & size).inflate(size.width));
    final c = size.center(Offset.zero), r = size.width / 2;
    final path = Path();
    for (var a = 0; a <= 72; a++) {
      final th = a / 72 * math.pi * 2;
      final rad = r * 1.02 * rr * (1 + .05 * (1 - rr) * math.sin(th * 7 + t * 9));
      final p = c + Offset(math.cos(th), math.sin(th)) * rad;
      a == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_RippleClipper old) => old.rr != rr || old.t != t;
}
