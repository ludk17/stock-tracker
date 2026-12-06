import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StatItem {
  const StatItem(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;
}

/// A grid of key figures: centered gray label above a bold value. No card
/// background. Labels break only where they contain '\n'; within a row all
/// labels take the same number of lines so the values line up. Values shrink
/// to fit.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.items, this.columns = 3});

  final List<StatItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      if (i > 0) rows.add(const SizedBox(height: AppSpacing.md));
      final rowItems = items.skip(i).take(columns);
      final lines = rowItems
          .map((e) => e.label.split('\n').length)
          .reduce((a, b) => a > b ? a : b);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++)
              Expanded(
                child: i + c < items.length
                    ? _Stat(items[i + c], labelLines: lines)
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.item, {required this.labelLines});
  final StatItem item;

  /// Lines the label takes, so every value in a row lines up.
  final int labelLines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    child: Column(
      children: [
        Text(
          item.label + '\n' * (labelLines - item.label.split('\n').length),
          textAlign: TextAlign.center,
          maxLines: labelLines,
          style: AppTextStyles.caption.copyWith(fontSize: 12, height: 1.2),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            item.value,
            maxLines: 1,
            style: AppTextStyles.bodyStrong.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: item.color ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}
