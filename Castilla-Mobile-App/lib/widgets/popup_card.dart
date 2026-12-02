import 'package:flutter/material.dart';

import '../l10n/tr.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'castilla_art.dart';

/// The parts every pop-up shares, in the app's 2026-12 "Takipsilim" design
/// (owner, 2026-12-03): the status pop-ups (lib/widgets/status_popup/), the
/// birthday pop-up and the LGU's occasion greetings.
///
/// A white card, rounded 24, on a soft shadow. Its top is a Castilla Deep
/// band with the faint gold banig weave and a gold edge, like Home's header
/// and the Profile card; the picture of the moment (the clay scene, the
/// cake, the officer's poster) sits on it. Below, on white: a gold eyebrow,
/// the title in Castilla Deep, the message in slate, and the main action as
/// the app's primary button (Castilla Deep, white type, rounded 14).
class PopupCard extends StatelessWidget {
  const PopupCard({super.key, required this.width, required this.maxHeight, required this.child});

  final double width;
  final double maxHeight;
  final Widget child;

  static const radius = 24.0;

  /// The card's soft lift off the dimmed page.
  static final shadow = [
    BoxShadow(
      color: AppColors.navy950.withValues(alpha: 0.30),
      blurRadius: 40,
      offset: const Offset(0, 16),
      spreadRadius: -8,
    ),
  ];

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    constraints: BoxConstraints(maxHeight: maxHeight),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadow,
    ),
    child: child,
  );
}

/// The card's Castilla Deep band: a deep gradient, the banig weave in gold
/// at 7 %, and a 3 pt gold edge along the bottom.
class PopupBand extends StatelessWidget {
  const PopupBand({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  /// The gold edge's thickness, kept clear of the band's content.
  static const edge = 3.0;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _BandPainter(),
    child: Padding(padding: padding.copyWith(bottom: padding.bottom + edge), child: child),
  );
}

class _BandPainter extends CustomPainter {
  const _BandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy800, AppColors.navy900, AppColors.navy950],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    paintWeave(canvas, size, AppColors.gold300.withValues(alpha: 0.07));
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - PopupBand.edge, size.width, PopupBand.edge),
      Paint()..color = AppColors.gold500,
    );
  }

  @override
  bool shouldRepaint(_BandPainter old) => false;
}

/// Close (X) on the band: a 44 pt round target, white on a faint white disc.
class PopupCloseButton extends StatelessWidget {
  const PopupCloseButton({super.key, required this.onPressed, this.buttonKey});

  final VoidCallback onPressed;

  /// A key for the tappable button itself, for tests and frame captures.
  final Key? buttonKey;

  /// Announced as one labelled button ("Close"), not only by its tooltip.
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr('Close'),
    excludeSemantics: true,
    onTap: onPressed,
    child: Material(
      color: AppColors.surface.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: IconButton(
        key: buttonKey,
        onPressed: onPressed,
        tooltip: tr('Close'),
        constraints: const BoxConstraints.tightFor(width: AppSizes.minTouchTarget, height: AppSizes.minTouchTarget),
        icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.surface),
      ),
    ),
  );
}

/// The pop-up's main action: the app's primary button (AppButton.primary)
/// at the large height, full width. Unlike AppButton it lets a long label
/// (in Filipino especially) take a second line rather than lose its end.
class PopupPrimaryButton extends StatefulWidget {
  const PopupPrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<PopupPrimaryButton> createState() => _PopupPrimaryButtonState();
}

class _PopupPrimaryButtonState extends State<PopupPrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.navy900,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy950.withValues(alpha: _down ? 0.08 : 0.18),
                  blurRadius: _down ? 2 : 10,
                  offset: Offset(0, _down ? 1 : 4),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Material(
              color: AppColors.clear,
              borderRadius: radius,
              child: InkWell(
                borderRadius: radius,
                onTap: widget.onPressed,
                onHighlightChanged: (v) => setState(() => _down = v),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.buttonHeightLg),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        widget.label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.button.copyWith(
                          color: AppColors.surface,
                          fontSize: AppTextSize.card,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A pop-up's quieter actions under the main one ("Salamat!", "Tingnan sa
/// Balita"): Castilla Deep text, a full 44 pt target.
class PopupTextButton extends StatelessWidget {
  const PopupTextButton({super.key, required this.label, required this.onPressed, this.muted = false});

  final String label;
  final VoidCallback onPressed;

  /// Slate rather than Castilla Deep, for "close" kinds of action.
  final bool muted;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(0, AppSizes.minTouchTarget),
      foregroundColor: muted ? AppColors.slate600 : AppColors.navy900,
      textStyle: const TextStyle(fontSize: AppTextSize.body, fontWeight: FontWeight.w600),
    ),
    child: Text(label),
  );
}

/// The gold eyebrow over a pop-up's title ("MALIGAYANG KAARAWAN").
class PopupEyebrow extends StatelessWidget {
  const PopupEyebrow(this.text, {super.key, this.semanticsLabel});

  final String text;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    semanticsLabel: semanticsLabel,
    style: const TextStyle(
      fontFamily: AppTypography.sans,
      fontSize: AppTextSize.label,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
      color: AppColors.gold700,
    ),
  );
}

/// A pop-up's title: Inter, bold, Castilla Deep.
const popupTitleStyle = TextStyle(
  fontFamily: AppTypography.sans,
  fontSize: AppTextSize.section,
  height: 1.25,
  fontWeight: FontWeight.w800,
  color: AppColors.navy900,
);

/// A pop-up's message: Inter, slate-600 (AA on white).
const popupMessageStyle = TextStyle(
  fontFamily: AppTypography.sans,
  fontSize: AppTextSize.body,
  height: 1.5,
  color: AppColors.slate600,
);
