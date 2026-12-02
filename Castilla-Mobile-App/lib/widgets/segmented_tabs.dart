import 'package:flutter/material.dart';
import '../theme/app_elevation.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A reusable pill/segmented tab control — same visual language reused for
/// the request Active/Done tabs and the Balita/Events tabs. Segments are
/// equal-width (via Expanded) so switching never shifts layout, and each
/// segment is padded to a comfortable tap target rather than relying on
/// tiny text-only hit areas.
class SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color accent;

  /// Small pills of equal width (2026-12 redesign), so the tabs share a row
  /// with a screen's filters: the selected one filled with [accent], the
  /// others white and outlined. Still a 44 pt touch target each. Give it a
  /// bounded width (an Expanded in that row).
  final bool compact;

  /// With [compact]: each pill hugs its label, in the smaller [PillButton.dense]
  /// size, so four pills fit one row on a phone.
  final bool hug;

  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.accent = AppColors.navy900,
    this.compact = false,
    this.hug = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact && hug) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: PillButton(dense: true, label: labels[i], selected: i == selectedIndex, accent: accent, onTap: () => onChanged(i)),
            ),
          ],
        ],
      );
    }
    if (compact) {
      return Row(
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs + 2),
            Expanded(
              child: PillButton(expand: true, label: labels[i], selected: i == selectedIndex, accent: accent, onTap: () => onChanged(i)),
            ),
          ],
        ],
      );
    }
    // A neumorphic well (2026-10 design) holding a raised white pill for the
    // selected segment.
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(color: AppColors.gold100, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: _Segment(
                label: labels[i],
                selected: i == selectedIndex,
                accent: accent,
                onTap: () => onChanged(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _Segment({required this.label, required this.selected, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.clear,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          // One line of text plus the padding came to 43 pt: a whole touch
          // target, as the design standard asks (found 2026-10-15).
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : AppColors.clear,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: selected ? [BoxShadow(color: AppElevation.tabPillShadow, blurRadius: 3, offset: const Offset(0, 1))] : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppTextSize.helper,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              color: selected ? accent : AppColors.slate600,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small pill (2026-12 redesign): 36 pt to the eye inside a 44 pt touch
/// target; filled with [accent] when [selected], otherwise white with a
/// slate edge. Used for compact tabs and the filter buttons beside them.
class PillButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;

  /// Takes all the width it is given; otherwise it hugs its label. Either
  /// way a label that does not fit ends in "…".
  final bool expand;

  /// Smaller type (12) and padding, for a row of four.
  final bool dense;

  const PillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.accent = AppColors.navy900,
    this.icon,
    this.trailingIcon,
    this.expand = false,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.surface : AppColors.slate700;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: dense ? AppTextSize.label : AppTextSize.helper, fontWeight: FontWeight.w600, color: ink),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Center(
            widthFactor: expand ? null : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: AppSizes.buttonHeightCompact,
              padding: EdgeInsets.symmetric(horizontal: dense ? AppSpacing.sm : (expand ? AppSpacing.xs + 2 : AppSpacing.md)),
              decoration: BoxDecoration(
                color: selected ? accent : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: selected ? accent : AppColors.slate200, width: 1.5),
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: 15, color: ink), const SizedBox(width: AppSpacing.xs)],
                  Flexible(child: text),
                  if (trailingIcon != null) ...[const SizedBox(width: 2), Icon(trailingIcon, size: dense ? 14 : 16, color: ink)],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
