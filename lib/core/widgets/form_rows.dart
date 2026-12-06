import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// A group of form rows on a card, separated by soft dividers (iOS style).
class FormSection extends StatelessWidget {
  const FormSection({super.key, required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title!.toUpperCase(),
            style: AppTextStyles.label.copyWith(fontSize: 12),
          ),
        ),
      Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: AppSpacing.lg,
                  color: AppColors.divider,
                ),
              children[i],
            ],
          ],
        ),
      ),
    ],
  );
}

/// Label on the left, a right-aligned widget on the right. Tappable if
/// [onTap] is set.
class FormRow extends StatelessWidget {
  const FormRow({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
    this.helper,
  });

  final String label;
  final Widget child;
  final VoidCallback? onTap;

  /// Small line under the label, e.g. "Disponible: 25".
  final Widget? helper;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.body),
                if (helper != null) ...[const SizedBox(height: 2), helper!],
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: child),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A borderless, right-aligned numeric input for [FormRow].
class NumberInput extends StatelessWidget {
  const NumberInput({
    super.key,
    required this.controller,
    this.hint = '0',
    this.suffix,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;

  /// Shown after the number, e.g. the currency code.
  final String? suffix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    textAlign: TextAlign.right,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    style: AppTextStyles.bodyStrong,
    cursorColor: AppColors.accent,
    decoration: InputDecoration(
      isDense: true,
      border: InputBorder.none,
      hintText: hint,
      hintStyle: AppTextStyles.bodyStrong.copyWith(
        color: AppColors.textTertiary,
      ),
      // A suffix icon is always visible (suffixText only shows when focused
      // or filled), so empty and filled fields line up.
      suffixIcon: suffix == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                suffix!,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
      suffixIconConstraints: const BoxConstraints(),
    ),
  );
}
