import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../domain/models/models.dart';
import 'holding_tile.dart';

class HoldingsList extends StatelessWidget {
  const HoldingsList({
    super.key,
    required this.holdings,
    this.logoOf,
    this.onTap,
    this.emptyMessage = 'Todavía no hay activos.',
    this.onAdd,
  });

  final List<Holding> holdings;
  final ValueChanged<Holding>? onTap;

  /// The logo of an asset, if it has one.
  final AssetLogo? Function(Asset)? logoOf;
  final String emptyMessage;

  /// Shown as a button in the empty state.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    if (holdings.isEmpty) return _empty();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Activos', trailing: '${holdings.length}'),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < holdings.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
          HoldingTile(
            holding: holdings[i],
            logo: logoOf?.call(holdings[i].asset),
            onTap: onTap == null ? null : () => onTap!(holdings[i]),
          ),
        ],
      ],
    );
  }

  Widget _empty() => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Column(
      children: [
        const Icon(
          Icons.inbox_outlined,
          size: 36,
          color: AppColors.textTertiary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          emptyMessage,
          style: AppTextStyles.body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Registra una compra para empezar.',
          style: AppTextStyles.caption,
        ),
        if (onAdd != null) ...[
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surfaceHigh,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Registrar operación'),
          ),
        ],
      ],
    ),
  );
}
