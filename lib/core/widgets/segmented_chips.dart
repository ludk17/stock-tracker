import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

enum ChipsSize { regular, compact }

/// A row of single-select chips. Used for the portfolio selector and for the
/// chart range selector.
///
/// [ChipsSize.regular] scrolls horizontally (open-ended lists);
/// [ChipsSize.compact] spreads its items across the full width (fixed lists).
class SegmentedChips<T> extends StatelessWidget {
  const SegmentedChips({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.size = ChipsSize.regular,
    this.trailing,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final ChipsSize size;

  /// Extra widget after the chips (regular size only), e.g. an add button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final compact = size == ChipsSize.compact;
    final chips = [
      for (final item in items)
        _Chip(
          label: labelOf(item),
          selected: item == selected,
          compact: compact,
          onTap: () {
            if (item == selected) return;
            HapticFeedback.selectionClick();
            onChanged(item);
          },
        ),
    ];

    if (compact) {
      return Row(children: [for (final c in chips) Expanded(child: c)]);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.screenPadding,
      child: Row(
        children: [
          for (final c in chips)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: c,
            ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A round "+" chip to put after a [SegmentedChips] row.
class AddChip extends StatelessWidget {
  const AddChip({super.key, required this.onTap, this.tooltip});

  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip ?? '',
    child: Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.add,
            size: 22,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: compact ? Alignment.center : null,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 0 : AppSpacing.lg,
            vertical: compact ? 7 : 9,
          ),
          decoration: BoxDecoration(
            color: selected
                ? (compact ? AppColors.surfaceHigh : AppColors.textPrimary)
                : (compact ? Colors.transparent : AppColors.surface),
            borderRadius: BorderRadius.circular(compact ? 8 : 999),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: selected
                  ? (compact ? AppColors.textPrimary : AppColors.background)
                  : AppColors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
