import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/opening_colors.dart';
import '../../widgets/seal_badge.dart';

/// Castilla's opening film, "Habi" (woven; 2026-12-02), played by
/// [SplashScreen] before the welcome pages.
///
/// Castilla's abaca is woven, so the film is a weave. Drawn for a 360 x 760
/// phone and scaled to cover any screen:
///
/// * 0 - 1.1 s: strips of natural abaca (gold) and dyed abaca (red) slide in
///   from the edges and interlace into a banig across the screen.
/// * 1.0 - 2.5 s: five diamond windows open in the weave, one after another,
///   each a small scene of what the town is known for: Malawmawan Island, its
///   springs and rivers, fresh seafood, root crops, and copra and abaca.
/// * 2.55 - 3.4 s: the windows gather into the centre as the weave parts,
///   a circle that stretches into a rounded frame, and the seal opens where
///   they meet.
/// * 4.0 - 5.0 s: the seal lifts, a gold flare draws the tagline's rules and
///   the name rises. The weave stays as an even frame round the screen, and
///   the seal and name sit centred in it.
///
/// Every colour is the app's own ([OpeningColors] maps each onto an
/// [AppColors] token). The seal is a widget, the welcome pages' [SealBadge],
/// so it can fly into their header when the film hands over.
class OpeningFilm extends StatelessWidget {
  const OpeningFilm({super.key, required this.time});

  /// Seconds into the film. Past [end] the scene holds, gently alive.
  final double time;

  /// The film's length: the name and tagline are fully in.
  static const end = 5.0;

  /// The name, and the town's motto.
  static const title = 'BAYAN NG CASTILLA';
  static const tagline = 'PROGRESIBONG CASTILLA';

  /// The film is painted in code and needs nothing loaded; kept so the
  /// splash can ask for it ahead of the first frame.
  static Future<void> preload() async {}

  @override
  Widget build(BuildContext context) {
    final t = time;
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

        // The part of the design space this screen shows.
        final visible = Rect.fromLTWH(-offset.dx / scale, -offset.dy / scale, size.width / scale, size.height / scale);
        final seal = _SealGeom.at(t);
        final tp = _oC(_seg(t, 4.15, 4.7));
        final gp = _oC(_seg(t, 4.3, 4.85));

        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: OpeningColors.navy),
            design(CustomPaint(painter: _WeavePainter(t, visible))),
            design(CustomPaint(painter: _WindowsPainter(t))),
            design(
              Stack(
                children: [
                  for (final win in _windows)
                    if (_labelIn(t, win) > 0)
                      Positioned(
                        left: win.at.dx - 88,
                        width: 176,
                        top: win.at.dy + win.d + 8 + 6 * (1 - _labelIn(t, win)),
                        child: Opacity(
                          opacity: _labelIn(t, win),
                          child: Center(child: _Label(win.label)),
                        ),
                      ),
                ],
              ),
            ),
            design(
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: _cx - seal.r,
                    top: seal.y - seal.r,
                    width: seal.r * 2,
                    height: seal.r * 2,
                    child: Opacity(
                      opacity: seal.a,
                      alwaysIncludeSemantics: true,
                      child: ClipPath(
                        clipper: _RevealClipper(seal.rr, t),
                        child: Hero(
                          tag: castillaSealHeroTag,
                          flightShuttleBuilder: sealFlightShuttle,
                          child: SealBadge(shadow: seal.rr, semanticLabel: 'Official seal of the Municipality of Castilla'),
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
                    // Inside the frame, clear of its gold line, on any screen.
                    left: visible.left + _frame + 16,
                    width: visible.width - 2 * (_frame + 16),
                    top: _titleTop + 14 * (1 - tp),
                    child: Opacity(
                      opacity: tp,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          OpeningFilm.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.openingTitle.copyWith(
                            shadows: [Shadow(color: OpeningColors.shade.withValues(alpha: 0.85), blurRadius: 14, offset: const Offset(0, 2))],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: visible.left + _frame + 16,
                    width: visible.width - 2 * (_frame + 16),
                    top: _taglineTop + 12 * (1 - gp),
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
                                  shadows: [Shadow(color: OpeningColors.shade.withValues(alpha: 0.95), blurRadius: 10, offset: const Offset(0, 1))],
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
        );
      },
    );
  }
}

/// One of the gold rules either side of the tagline, drawn out from the text.
class _Rule extends StatelessWidget {
  const _Rule({required this.grow, required this.from});

  final double grow;
  final Alignment from;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scaleX: grow,
    alignment: from,
    child: Container(width: 26, height: 1.5, color: OpeningColors.gold),
  );
}

/// A window's name, on a small dark tab so it reads over the weave.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: OpeningColors.shade.withValues(alpha: .88),
      borderRadius: BorderRadius.circular(3),
      border: Border.all(color: OpeningColors.gold.withValues(alpha: .7), width: .8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: AppTypography.openingLabel),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// The film's clock.

const _w = 360.0, _h = 760.0;
const _cx = 180.0, _cy = 379.0;

/// The name's and the tagline's tops, and the flare between them: the seal
/// (lifted to _cy - 40) and these sit as one group centred on the screen.
const _titleTop = 481.0, _taglineTop = 523.0, _flareY = 530.0;

/// The weave's centre, where it parts.
const _wc = Offset(_cx, 380);

double _cl(double x) => x.clamp(0.0, 1.0);
double _seg(double t, double a, double b) => _cl((t - a) / (b - a));
double _lerp(double a, double b, double p) => a + (b - a) * p;
double _oC(double p) => 1 - math.pow(1 - p, 3).toDouble();
double _oQ(double p) => 1 - math.pow(1 - p, 5).toDouble();
double _ioC(double p) => p < .5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3) / 2;

/// Eases out past the mark and settles back: a window snapping open.
double _oB(double p) {
  const c1 = 1.70158, c3 = c1 + 1;
  return 1 + c3 * math.pow(p - 1, 3) + c1 * math.pow(p - 1, 2);
}

/// Where the weave has parted: a circle from the centre that, once it meets
/// the sides, stretches into a rounded rectangle inset evenly from every edge
/// of the screen, so the weave stays as an even frame. Null before it starts.
RRect? _opening(double t, Rect visible) {
  final e = _ioC(_seg(t, 2.6, 3.5));
  if (e <= 0) return null;
  final full = visible.deflate(_frame);
  final lo = math.min(full.width, full.height), hi = math.max(full.width, full.height);
  final s = e * hi;
  final w = math.min(s, full.width), h = math.min(s, full.height);
  final k = hi > lo ? _cl((s - lo) / (hi - lo)) : 1.0;
  final r = _lerp(math.min(w, h) / 2, 28, k);
  return RRect.fromRectAndRadius(Rect.fromCenter(center: full.center, width: w, height: h), Radius.circular(r));
}

/// The weave's width around the opening, on every side.
const _frame = 22.0;

/// The seal's centre height, radius, how far it has opened, and opacity.
class _SealGeom {
  const _SealGeom(this.y, this.r, this.rr, this.a);

  factory _SealGeom.at(double t) {
    final u = _ioC(_seg(t, 4.0, 4.6));
    final s = .92 + .08 * _oQ(_seg(t, 3.0, 3.9));
    return _SealGeom(_cy - 40 * u, 115 * s, _oC(_seg(t, 3.0, 3.65)), _seg(t, 3.0, 3.1));
  }

  final double y, r, rr, a;
}

// ---------------------------------------------------------------------------
// The weave: a banig of two families of strips at right angles, each going
// over and under the other in turn.

class _WeavePainter extends CustomPainter {
  _WeavePainter(this.t, this.visible);

  final double t;
  final Rect visible;

  static const _s = 34.0, _n = 13, _r = 470.0;

  static const _natural = [OpeningColors.gold, OpeningColors.abacaStemTop, OpeningColors.trunkLight];
  static const _dyed = [OpeningColors.camote, OpeningColors.seaFallbackTop, OpeningColors.fishBack];

  /// How far strip [i] of a family has slid in, from -_r to _r.
  double _reach(int i, double delay) {
    final d = (i + .5).abs() * .034 + delay;
    return _lerp(-_r, _r, _oC(_seg(t, .05 + d, .6 + d)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final hole = _opening(t, visible);
    canvas.save();
    if (hole != null) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(const Rect.fromLTRB(-600, -600, 960, 1360))
          ..addRRect(hole),
      );
    }
    canvas.translate(_wc.dx, _wc.dy);
    canvas.rotate(math.pi / 4);
    // A breath of movement, so the weave is alive while it holds.
    canvas.translate(math.sin(t * .8) * 2, 0);

    // In the rotated frame the natural strips run down (along v) and the dyed
    // ones run left (along u). A natural strip i covers u in [i*s, (i+1)*s].
    final down = [for (var i = -_n; i < _n; i++) _reach(i, 0)];
    final left = [for (var j = -_n; j < _n; j++) -_reach(j, .12)];

    for (var j = -_n; j < _n; j++) {
      final from = left[j + _n];
      if (from >= _r) continue;
      _strip(canvas, Rect.fromLTRB(from, j * _s, _r, (j + 1) * _s), _dyed[(j % 3 + 3) % 3], false);
    }
    for (var i = -_n; i < _n; i++) {
      final to = down[i + _n];
      if (to <= -_r) continue;
      _strip(canvas, Rect.fromLTRB(i * _s, -_r, (i + 1) * _s, to), _natural[(i % 3 + 3) % 3], true);
    }
    // Where a dyed strip goes over, it is drawn again on top, shaded where
    // it dips under at each end of the cell.
    for (var j = -_n; j < _n; j++) {
      final from = left[j + _n];
      for (var i = -_n; i < _n; i++) {
        if ((i + j).isOdd) continue;
        final cell = Rect.fromLTRB(i * _s, j * _s, (i + 1) * _s, (j + 1) * _s);
        if (cell.left < from) continue;
        _strip(canvas, cell, _dyed[(j % 3 + 3) % 3], false);
        _dip(canvas, cell, false);
      }
    }
    // And where a natural strip goes over, it too dips at the cell's ends.
    for (var i = -_n; i < _n; i++) {
      final to = down[i + _n];
      for (var j = -_n; j < _n; j++) {
        if ((i + j).isEven) continue;
        final cell = Rect.fromLTRB(i * _s, j * _s, (i + 1) * _s, (j + 1) * _s);
        if (cell.bottom > to || cell.left < left[j + _n]) continue;
        _dip(canvas, cell, true);
      }
    }
    // Once the windows open the weave steps back, so they read first.
    final dim = _seg(t, .95, 1.5);
    if (dim > 0) canvas.drawPaint(Paint()..color = OpeningColors.shade.withValues(alpha: .42 * dim));
    canvas.restore();

    // A gold edge where the weave parts.
    if (hole != null) {
      canvas.drawRRect(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = OpeningColors.goldLight.withValues(alpha: .8),
      );
      canvas.drawRRect(
        hole.deflate(6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = OpeningColors.gold.withValues(alpha: .5),
      );
    }
  }

  /// A length of strip with its fibre running along it.
  void _strip(Canvas canvas, Rect r, Color color, bool vertical) {
    canvas.drawRect(r.deflate(.6), Paint()..color = color);
    final fibre = Paint()
      ..strokeWidth = .6
      ..color = OpeningColors.cloud.withValues(alpha: vertical ? .22 : .14);
    for (final f in const [.22, .5, .78]) {
      if (vertical) {
        final x = r.left + r.width * f;
        canvas.drawLine(Offset(x, r.top), Offset(x, r.bottom), fibre);
      } else {
        final y = r.top + r.height * f;
        canvas.drawLine(Offset(r.left, y), Offset(r.right, y), fibre);
      }
    }
  }

  /// The shade where a strip, going over, dips under its neighbours.
  void _dip(Canvas canvas, Rect cell, bool vertical) {
    final a = vertical ? cell.topCenter : cell.centerLeft;
    final b = vertical ? cell.bottomCenter : cell.centerRight;
    canvas.drawRect(
      cell.deflate(.6),
      Paint()
        ..shader = ui.Gradient.linear(
          a,
          b,
          [
            OpeningColors.shade.withValues(alpha: .38),
            OpeningColors.shade.withValues(alpha: 0),
            OpeningColors.cloud.withValues(alpha: .08),
            OpeningColors.shade.withValues(alpha: 0),
            OpeningColors.shade.withValues(alpha: .38),
          ],
          const [0, .22, .5, .78, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_WeavePainter old) => old.t != t || old.visible != visible;
}

// ---------------------------------------------------------------------------
// The windows: five diamonds that open in the weave, each a small scene.

typedef _Scene = void Function(Canvas canvas, double d, double t);

class _Window {
  const _Window(this.at, this.d, this.open, this.label, this.scene);

  /// Its centre, its half-diagonal, and when it starts to open.
  final Offset at;
  final double d, open;
  final String label;
  final _Scene scene;
}

const _windows = [
  _Window(Offset(_cx, _cy), 76, 1.0, 'MALAWMAWAN ISLAND', _island),
  _Window(Offset(86, _cy - 152), 58, 1.25, 'SPRINGS & RIVERS', _springs),
  _Window(Offset(274, _cy - 152), 58, 1.45, 'FRESH SEAFOOD', _seafood),
  _Window(Offset(86, _cy + 162), 58, 1.65, 'ROOT CROPS', _roots),
  _Window(Offset(274, _cy + 162), 58, 1.85, 'COPRA & ABACA', _copra),
];

/// How far a window has gathered into the centre (0 - 1).
double _gather(double t, _Window w) => _ioC(_seg(t, 2.55 + (w.open - 1) * .08, 3.15 + (w.open - 1) * .08));

double _labelIn(double t, _Window w) => _seg(t, w.open + .3, w.open + .5) * (1 - _seg(t, 2.4, 2.6));

class _WindowsPainter extends CustomPainter {
  _WindowsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // The centre window last, on top as the others gather into it.
    for (final w in [..._windows.skip(1), _windows.first]) {
      final open = _seg(t, w.open, w.open + .5);
      if (open <= 0) continue;
      final g = _gather(t, w);
      final alpha = 1 - _seg(t, 2.95 + (w.open - 1) * .08, 3.3 + (w.open - 1) * .08);
      if (alpha <= 0) continue;
      final at = Offset.lerp(w.at, const Offset(_cx, _cy), g)!;
      final k = _oB(open) * (1 - .8 * g);
      final d = w.d;
      final diamond = Path()
        ..moveTo(0, -d)
        ..lineTo(d, 0)
        ..lineTo(0, d)
        ..lineTo(-d, 0)
        ..close();

      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(g * math.pi / 2);
      canvas.scale(k);
      if (alpha < 1) canvas.saveLayer(null, Paint()..color = AppColors.surface.withValues(alpha: alpha));
      canvas.drawPath(
        diamond.shift(const Offset(0, 5)),
        Paint()
          ..color = OpeningColors.shade.withValues(alpha: .55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.save();
      canvas.clipPath(diamond);
      w.scene(canvas, d, t);
      canvas.restore();
      // The frame: a gold edge with a fine pale line inside it.
      canvas.drawPath(
        diamond,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.miter
          ..color = OpeningColors.gold,
      );
      canvas.drawPath(
        diamond.transform(Matrix4.diagonal3Values(.9, .9, 1).storage),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8
          ..color = OpeningColors.cloud.withValues(alpha: .7),
      );
      if (alpha < 1) canvas.restore();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_WindowsPainter old) => old.t != t;
}

// ---- The scenes, each in its window's own frame: centred, -d to d.

void _sky(Canvas canvas, double d, List<Color> colors, List<double> stops, double toY) {
  canvas.drawRect(
    Rect.fromLTRB(-d, -d, d, d),
    Paint()..shader = ui.Gradient.linear(Offset(0, -d), Offset(0, toY), colors, stops),
  );
}

Paint _fill(Color c, [double a = 1]) => Paint()..color = c.withValues(alpha: a);

Paint _line(Color c, double w, [double a = 1]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..color = c.withValues(alpha: a);

/// Malawmawan Island at sunset: the sun on the bay, the island's white beach
/// and palms.
void _island(Canvas canvas, double d, double t) {
  _sky(canvas, d, const [OpeningColors.camote, OpeningColors.blue, OpeningColors.goldLight], const [0, .6, 1], 10);
  final sunY = _lerp(14, -4, _oC(_seg(t, 1.1, 2.6)));
  canvas.drawCircle(Offset(18, sunY), 30, _fill(OpeningColors.goldLight, .45));
  canvas.drawCircle(Offset(18, sunY), 15, _fill(OpeningColors.flareCore));
  // The bay.
  canvas.drawRect(
    Rect.fromLTRB(-d, 12, d, d),
    Paint()..shader = ui.Gradient.linear(const Offset(0, 12), Offset(0, d), const [OpeningColors.seaFallbackTop, OpeningColors.navy]),
  );
  for (var i = 0; i < 7; i++) {
    final y = 17.0 + i * 6.5;
    final w = 8 + i * 4.0;
    final x = 18 + math.sin(t * 3 + i * 1.7) * 3;
    canvas.drawLine(Offset(x - w / 2, y), Offset(x + w / 2, y), _line(OpeningColors.goldLight, 1.4, .8 - i * .08));
  }
  // The island and its beach.
  final island = Path()
    ..moveTo(-62, 13)
    ..quadraticBezierTo(-50, 2, -36, 0)
    ..quadraticBezierTo(-22, -6, -8, 1)
    ..quadraticBezierTo(4, 6, 10, 13)
    ..close();
  canvas.drawPath(island, _fill(OpeningColors.shade));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-56, 10.5, 6, 13.5), const Radius.circular(2)), _fill(OpeningColors.sand));
  for (final (x, h, lean) in const [(-44.0, 18.0, -.3), (-30.0, 22.0, -.05), (-20.0, 16.0, .25)]) {
    final base = Offset(x, 2);
    final top = base + Offset(lean * h, -h + math.sin(t * 2 + x) * .6);
    canvas.drawPath(Path()..moveTo(base.dx, base.dy)..quadraticBezierTo(base.dx, base.dy - h * .6, top.dx, top.dy), _line(OpeningColors.shade, 1.6));
    for (final ang in const [-2.8, -2.2, -1.1, -.4, .25]) {
      final end = top + Offset(math.cos(ang), math.sin(ang) * .5 + .45) * 9;
      canvas.drawLine(top, end, _line(OpeningColors.shade, 2));
    }
  }
  // A banca heading home.
  final bx = _lerp(60, 34, _seg(t, 1.2, 3.0));
  canvas.drawPath(
    Path()
      ..moveTo(bx - 9, 30)
      ..lineTo(bx + 9, 30)
      ..lineTo(bx + 6, 34)
      ..lineTo(bx - 6, 34)
      ..close(),
    _fill(OpeningColors.shade),
  );
  canvas.drawLine(Offset(bx - 13, 32), Offset(bx + 13, 32), _line(OpeningColors.shade, .9));
  canvas.drawLine(Offset(bx, 30), Offset(bx, 20), _line(OpeningColors.shade, .9));
}

/// A spring wells up in the hills and runs down as a river.
void _springs(Canvas canvas, double d, double t) {
  _sky(canvas, d, const [OpeningColors.goldLight, OpeningColors.abacaFibre], const [0, 1], 0);
  canvas.drawPath(
    Path()
      ..moveTo(-d, -4)
      ..quadraticBezierTo(-20, -40, 10, -18)
      ..quadraticBezierTo(30, -38, d, -10)
      ..lineTo(d, d)
      ..lineTo(-d, d)
      ..close(),
    _fill(OpeningColors.leafDark),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-d, 14)
      ..quadraticBezierTo(-10, -8, 20, 6)
      ..quadraticBezierTo(40, 14, d, 8)
      ..lineTo(d, d)
      ..lineTo(-d, d)
      ..close(),
    _fill(OpeningColors.green),
  );
  // The river, from the spring down to the bottom of the window.
  final river = Path()
    ..moveTo(4, -20)
    ..cubicTo(14, -8, -14, 0, -2, 12)
    ..cubicTo(10, 24, -18, 32, -6, 60);
  canvas.drawPath(river, _line(OpeningColors.seaFallbackTop, 7));
  canvas.drawPath(river, _line(OpeningColors.blue, 4.5));
  final metric = river.computeMetrics().first;
  for (var k = 0; k < 5; k++) {
    final s = (k * 18 + t * 30) % metric.length;
    canvas.drawPath(metric.extractPath(s, math.min(metric.length, s + 5)), _line(OpeningColors.cloud, 1.4, .9));
  }
  // The spring's rings.
  for (var j = 0; j < 3; j++) {
    final p = (t * 1.1 + j / 3) % 1;
    canvas.save();
    canvas.translate(4, -21);
    canvas.scale(1, .45);
    canvas.drawCircle(Offset.zero, 2 + 9 * p, _line(OpeningColors.cloud, 1.1, (1 - p) * .9));
    canvas.restore();
  }
  // Stones on the banks.
  for (final (x, y, r) in const [(-16.0, 20.0, 3.0), (10.0, 34.0, 2.5), (-20.0, 42.0, 2.2), (14.0, 2.0, 2.0)]) {
    canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.5), _fill(OpeningColors.sand, .85));
  }
}

/// Under the bay: fish going by, a crab on the sand, light from above.
void _seafood(Canvas canvas, double d, double t) {
  _sky(canvas, d, const [OpeningColors.seaFallbackTop, OpeningColors.navy, OpeningColors.shade], const [0, .55, 1], d);
  for (final x in const [-24.0, 0.0, 22.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(x - 3, -d)
        ..lineTo(x + 3, -d)
        ..lineTo(x + 14, d)
        ..lineTo(x - 2, d)
        ..close(),
      _fill(OpeningColors.goldLight, .07 + .04 * math.sin(t * 2 + x)),
    );
  }
  // Sand, and seagrass swaying.
  canvas.drawPath(
    Path()
      ..moveTo(-d, 34)
      ..quadraticBezierTo(0, 26, d, 36)
      ..lineTo(d, d)
      ..lineTo(-d, d)
      ..close(),
    _fill(OpeningColors.sand, .8),
  );
  for (final (x, h) in const [(-28.0, 26.0), (-22.0, 18.0), (26.0, 22.0), (31.0, 15.0)]) {
    final sway = math.sin(t * 2.2 + x) * 4;
    canvas.drawPath(
      Path()
        ..moveTo(x, 34)
        ..quadraticBezierTo(x + sway, 34 - h * .5, x + sway * 1.5, 34 - h),
      _line(OpeningColors.green, 2.2),
    );
  }
  // The crab, sidling.
  final cx = math.sin(t * 1.4) * 6;
  canvas.save();
  canvas.translate(cx, 36);
  for (final s in const [-1.0, 1.0]) {
    for (var k = 0; k < 3; k++) {
      canvas.drawLine(Offset(s * 4, 1), Offset(s * (9 + k * 1.5), 4 + k * 1.5), _line(OpeningColors.camote, 1.1));
    }
    canvas.drawLine(Offset(s * 5, -2), Offset(s * 9, -7), _line(OpeningColors.camote, 1.4));
    canvas.drawCircle(Offset(s * 10, -9), 2.8, _fill(OpeningColors.fishBack));
  }
  canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 15, height: 9), _fill(OpeningColors.fishBack));
  canvas.drawOval(Rect.fromCenter(center: const Offset(-2, -2), width: 7, height: 3), _fill(OpeningColors.fishFin, .7));
  for (final s in const [-1.0, 1.0]) {
    canvas.drawCircle(Offset(s * 2.5, -5.5), 1.2, _fill(OpeningColors.shade));
  }
  canvas.restore();
  // Fish, going by in both directions.
  for (final (y, speed, len, phase) in const [(-22.0, 34.0, 22.0, 0.0), (-2.0, -26.0, 17.0, 40.0), (12.0, 40.0, 13.0, 70.0)]) {
    final span = 2 * d + 30;
    final x = ((phase + t * speed) % span + span) % span - d - 15;
    canvas.save();
    canvas.translate(x, y + math.sin(t * 3 + phase) * 1.5);
    if (speed < 0) canvas.scale(-1, 1);
    _fish(canvas, len, t);
    canvas.restore();
  }
  // Bubbles.
  for (var k = 0; k < 6; k++) {
    final p = (t * .5 + k / 6) % 1;
    canvas.drawCircle(Offset(-10 + k * 5 + math.sin(p * 9 + k) * 2, _lerp(30, -d, p)), 1 + k % 2 * .6, _line(OpeningColors.cloud, .7, .7 * (1 - p)));
  }
}

/// A fish, facing right, [len] long.
void _fish(Canvas canvas, double len, double t) {
  final L = len;
  canvas.save();
  canvas.translate(-L * .34, 0);
  canvas.rotate(math.sin(t * 14) * .18);
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(-L * .26, -L * .2)
      ..quadraticBezierTo(-L * .17, 0, -L * .26, L * .2)
      ..close(),
    _fill(OpeningColors.fishFin),
  );
  canvas.restore();
  final body = Path()
    ..moveTo(L * .5, 0)
    ..cubicTo(L * .36, -L * .22, -L * .2, -L * .22, -L * .38, 0)
    ..cubicTo(-L * .2, L * .18, L * .36, L * .18, L * .5, 0)
    ..close();
  canvas.drawPath(
    body,
    Paint()..shader = ui.Gradient.linear(Offset(0, -L * .18), Offset(0, L * .15), const [OpeningColors.fishBack, OpeningColors.camoteShine, OpeningColors.cloud], const [0, .5, 1]),
  );
  canvas.drawCircle(Offset(L * .36, -L * .04), L * .045, _fill(OpeningColors.shade));
}

/// Root crops: gabi leaves above the soil, camote and cassava below it.
void _roots(Canvas canvas, double d, double t) {
  _sky(canvas, d, const [OpeningColors.goldLight, OpeningColors.sand], const [0, 1], -6);
  // The soil, in section.
  canvas.drawRect(
    Rect.fromLTRB(-d, -6, d, d),
    Paint()..shader = ui.Gradient.linear(const Offset(0, -6), Offset(0, d), const [OpeningColors.soilLight, OpeningColors.soilDark]),
  );
  for (var k = 0; k < 14; k++) {
    final x = -d + (k * 37 % 100) / 100 * 2 * d, y = 4 + (k * 53 % 100) / 100 * (d - 4);
    canvas.drawCircle(Offset(x, y), .9, _fill(OpeningColors.sand, .25));
  }
  final grow = _oC(_seg(t, 1.9, 2.5));
  // Cassava: long roots fanning down.
  for (final (ang, len) in const [(1.25, 34.0), (1.75, 30.0), (2.1, 24.0)]) {
    final end = Offset(-14 + math.cos(ang) * len * grow, -4 + math.sin(ang) * len * grow);
    canvas.drawLine(const Offset(-14, -4), end, _line(OpeningColors.trunkLight, 4.5 * grow + .5));
  }
  // Camote: red tubers swelling.
  for (final (x, y, w, a) in const [(14.0, 10.0, 22.0, .4), (22.0, 26.0, 18.0, -.3), (4.0, 24.0, 15.0, .9)]) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(a);
    final r = Rect.fromCenter(center: Offset.zero, width: w * grow, height: w * .55 * grow);
    if (!r.isEmpty) {
      canvas.drawOval(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [OpeningColors.camoteShine, OpeningColors.camote], const [0, .6]));
    }
    canvas.restore();
  }
  canvas.drawLine(const Offset(14, -6), const Offset(14, 4), _line(OpeningColors.leafDark, 1.2));
  // Gabi leaves above.
  for (final (base, tip, rot, k) in const [
    (Offset(-14, -6), Offset(-26, -34), -.6, .55),
    (Offset(-14, -6), Offset(-6, -46), .1, .65),
    (Offset(14, -6), Offset(24, -36), .55, .55),
  ]) {
    canvas.drawLine(base, tip, _line(OpeningColors.leafLight, 1.6));
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(rot + math.sin(t * 2.4 + tip.dx) * .06);
    canvas.scale(k);
    final leaf = Path()
      ..moveTo(0, -4)
      ..cubicTo(-10, -16, -32, -8, -27, 10)
      ..cubicTo(-22, 26, -6, 36, 0, 46)
      ..cubicTo(6, 36, 22, 26, 27, 10)
      ..cubicTo(32, -8, 10, -16, 0, -4)
      ..close();
    canvas.drawPath(leaf, Paint()..shader = ui.Gradient.linear(const Offset(-20, -8), const Offset(20, 40), const [OpeningColors.leafLight, OpeningColors.leafDark]));
    for (final end in const [Offset(0, 40), Offset(-20, 20), Offset(20, 20)]) {
      canvas.drawLine(const Offset(0, 2), end, _line(OpeningColors.leafEdge, 1, .55));
    }
    canvas.restore();
  }
}

/// Copra and abaca: a coconut palm, halved nuts drying, an abaca plant.
void _copra(Canvas canvas, double d, double t) {
  _sky(canvas, d, const [OpeningColors.goldLight, OpeningColors.blue], const [0, 1], d);
  // The ground.
  canvas.drawRect(Rect.fromLTRB(-d, 26, d, d), _fill(OpeningColors.soilLight));
  // The palm: a ringed trunk curving up, a crown of fronds, its nuts.
  const a = Offset(-8, 30), c = Offset(-4, 2), top = Offset(-16, -22);
  final trunk = Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(c.dx, c.dy, top.dx, top.dy);
  canvas.drawPath(trunk, _line(OpeningColors.trunkDark, 5.5));
  canvas.drawPath(trunk, _line(OpeningColors.trunkLight, 3.5));
  final sway = math.sin(t * 2) * .06;
  for (final ang in const [-2.9, -2.3, -1.7, -1.05, -.45, .15]) {
    final a2 = ang + sway;
    final end = top + Offset(math.cos(a2), math.sin(a2) * .7 + .35) * 24;
    final mid = top + Offset(math.cos(a2), math.sin(a2) * .7) * 13 + const Offset(0, -4);
    final frond = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
    canvas.drawPath(frond, _line(OpeningColors.green, 3.2));
    canvas.drawPath(frond, _line(OpeningColors.leafLight, 1.2));
  }
  for (final o in const [Offset(-3, 4), Offset(3, 6), Offset(0, 10)]) {
    canvas.drawCircle(top + o, 3.6, _fill(OpeningColors.nutGreen));
  }
  // Abaca: a pale stem and long paddle leaves.
  canvas.drawLine(const Offset(22, 30), const Offset(23, -4), _line(OpeningColors.abacaStemTop, 5));
  for (final (end, ctrl) in const [(Offset(40, -20), Offset(36, -2)), (Offset(8, -26), Offset(13, -6)), (Offset(28, -34), Offset(25, -18))]) {
    final leaf = Path()
      ..moveTo(23, -4)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
    canvas.drawPath(leaf, _line(OpeningColors.green, 7));
    canvas.drawPath(leaf, _line(OpeningColors.abacaFibre, .8, .7));
  }
  // Copra: halved nuts drying, white meat in brown shells.
  for (final x in const [-11.0, 1.0, 13.0]) {
    canvas.drawOval(Rect.fromCenter(center: Offset(x, 37), width: 11, height: 7), _fill(OpeningColors.nutBrown));
    canvas.drawOval(Rect.fromCenter(center: Offset(x, 36.3), width: 8, height: 4.2), _fill(OpeningColors.cloud));
  }
}

// ---------------------------------------------------------------------------
// Over the seal: its sweep of light and its rings, and the gold flare.

class _LightPainter extends CustomPainter {
  _LightPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final seal = _SealGeom.at(t);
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
            [OpeningColors.cloud.withValues(alpha: 0), OpeningColors.cloud.withValues(alpha: .5), OpeningColors.cloud.withValues(alpha: 0)],
            const [0, .5, 1],
          ),
      );
      canvas.restore();
    }

    for (final (start, light) in const [(3.0, false), (3.16, true), (4.05, false)]) {
      final p = _seg(t, start, start + 1.0);
      if (p <= 0 || p >= 1) continue;
      final late = start > 4;
      final color = light ? OpeningColors.goldLight : OpeningColors.cloud;
      canvas.drawCircle(
        centre,
        r * (late ? 1 : seal.rr) + 70 * _oC(p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - p) + .5
          ..color = color.withValues(alpha: (1 - p) * (late ? .3 : .5)),
      );
    }

    final p = _seg(t, 3.75, 4.35);
    if (p > 0 && p < 1) {
      final a = math.sin(math.pi * p);
      canvas.save();
      canvas.translate(_cx, _flareY);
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

/// The seal opens from its centre: a circle, faintly wavering at its edge,
/// growing to full size.
class _RevealClipper extends CustomClipper<Path> {
  _RevealClipper(this.rr, this.t);

  final double rr, t;

  @override
  Path getClip(Size size) {
    if (rr >= 1) return Path()..addRect((Offset.zero & size).inflate(size.width));
    final c = size.center(Offset.zero), r = size.width / 2;
    final path = Path();
    for (var a = 0; a <= 72; a++) {
      final th = a / 72 * math.pi * 2;
      final rad = r * 1.02 * rr * (1 + .05 * (1 - rr) * math.sin(th * 8 + t * 9));
      final p = c + Offset(math.cos(th), math.sin(th)) * rad;
      a == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_RevealClipper old) => old.rr != rr || old.t != t;
}
