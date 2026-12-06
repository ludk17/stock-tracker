import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/asset_avatar.dart';
import '../../core/widgets/performance_chart.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../core/widgets/value_header.dart';
import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../transaction/transaction_screen.dart';
import 'asset_detail_providers.dart';
import 'widgets/movement_tile.dart';
import 'widgets/position_stats.dart';
import '../market/market_data_providers.dart';

/// Detail of one asset within a scope: price chart, position and the
/// timeline of buys, sells and dividends. Amounts are in the asset's currency.
class AssetDetailScreen extends ConsumerStatefulWidget {
  const AssetDetailScreen({
    super.key,
    required this.asset,
    required this.scope,
  });

  final Asset asset;
  final PortfolioScope scope;

  @override
  ConsumerState<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends ConsumerState<AssetDetailScreen> {
  ChartRange _range = ChartRange.d1;
  PricePoint? _scrub;

  /// Keeps the last data on screen while a new range loads (no flicker).
  AssetDetail? _last;

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final async = ref.watch(
      assetDetailProvider((scope: widget.scope, asset: asset, range: _range)),
    );
    final detail = async.value ?? _last;
    if (async.value != null) _last = async.value;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 72,
        title: _AssetTitle(
          asset: asset,
          logo: ref.watch(logoOfProvider)(asset),
        ),
      ),
      body: detail == null
          ? Center(
              child: async.hasError
                  ? Text('No se pudo cargar: ${async.error}')
                  : const CircularProgressIndicator(),
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: PositionStats(
                    summary: detail.position.summary,
                    currency: asset.currency,
                    crypto: asset.market == Market.crypto,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: ValueHeader(
                    label: 'Precio',
                    currency: asset.currency,
                    crypto: asset.market == Market.crypto,
                    data: ValueHeaderData.fromSeries(
                      series: detail.priceHistory,
                      current: detail.price,
                      range: _range,
                      scrub: _scrub,
                    ),
                  ),
                ),
                if (detail.priceHistory.length < 2)
                  const ChartPlaceholder(
                    message:
                        'Todavía no hay historial de precios para este rango. '
                        'La app lo va guardando cada vez que actualiza los '
                        'precios.',
                  )
                else
                  PerformanceChart(
                    points: detail.priceHistory,
                    onScrub: (p) => setState(() => _scrub = p),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: SegmentedChips<ChartRange>(
                    items: ChartRange.values,
                    selected: _range,
                    labelOf: (r) => r.label,
                    size: ChipsSize.compact,
                    onChanged: (r) => setState(() {
                      _range = r;
                      _scrub = null;
                    }),
                  ),
                ),
                Padding(
                  padding: AppSpacing.screenPadding,
                  child: _Timeline(
                    lines: detail.position.lines,
                    currency: asset.currency,
                    crypto: asset.market == Market.crypto,
                    portfolioNames: widget.scope is AllPortfolios
                        ? detail.portfolioNames
                        : null,
                  ),
                ),
              ],
            ),
      floatingActionButton: detail == null
          ? null
          : FloatingActionButton(
              tooltip: 'Registrar operación',
              backgroundColor: AppColors.textPrimary,
              foregroundColor: AppColors.background,
              shape: const CircleBorder(),
              onPressed: () => openTransaction(
                context,
                initial: AssetQuote(asset, detail.price),
                portfolioId: switch (widget.scope) {
                  SinglePortfolio(:final portfolioId) => portfolioId,
                  AllPortfolios() =>
                    detail.position.lines.isEmpty
                        ? null
                        : detail.position.lines.first.movement.portfolioId,
                },
              ),
              child: const Icon(Icons.add, size: 28),
            ),
    );
  }
}

class _AssetTitle extends StatelessWidget {
  const _AssetTitle({required this.asset, this.logo});
  final Asset asset;
  final AssetLogo? logo;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AssetAvatar(asset: asset, logo: logo, size: 30),
          const SizedBox(width: AppSpacing.sm),
          Text(
            asset.symbol,
            style: AppTextStyles.title.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      const SizedBox(height: 2),
      Text(
        asset.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.body.copyWith(fontSize: 15),
      ),
    ],
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.lines,
    required this.currency,
    required this.crypto,
    required this.portfolioNames,
  });

  final List<MovementLine> lines;
  final String currency;
  final bool crypto;

  /// Non-null in the consolidated view, to label each movement.
  final Map<String, String>? portfolioNames;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(title: 'Movimientos', trailing: '${lines.length}'),
      const SizedBox(height: AppSpacing.xs),
      for (var i = 0; i < lines.length; i++) ...[
        if (i > 0)
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
        MovementTile(
          line: lines[i],
          currency: currency,
          crypto: crypto,
          portfolioName: portfolioNames?[lines[i].movement.portfolioId],
        ),
      ],
    ],
  );
}
