import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// A filter button that opens a picker. When [value] is set it shows it
/// highlighted, with an × that clears it.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.onClear,
  });

  /// Shown while nothing is picked, e.g. "Moneda".
  final String label;

  /// What is picked, e.g. "USD"; null while the filter is off.
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    final fg = active ? AppColors.background : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(
            left: AppSpacing.md,
            right: active && onClear != null ? AppSpacing.xs : AppSpacing.sm,
            top: 7,
            bottom: 7,
          ),
          decoration: BoxDecoration(
            color: active ? AppColors.textPrimary : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value ?? label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              const SizedBox(width: 2),
              if (active && onClear != null)
                Semantics(
                  button: true,
                  label: 'Quitar filtro $label',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onClear!();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.close_rounded, size: 16, color: fg),
                    ),
                  ),
                )
              else
                Icon(Icons.expand_more_rounded, size: 18, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
