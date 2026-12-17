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
import '../../core/widgets/movement_tile.dart';
import 'widgets/position_stats.dart';
import '../market/market_data_providers.dart';
import '../watchlist/watchlist_providers.dart';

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
        actions: [
          _StarButton(
            watched: ref.watch(isWatchedProvider(asset)).value,
            onPressed: detail == null
                ? null
                : (on) => _setWatched(AssetQuote(asset, detail.price), on),
          ),
        ],
      ),
      body: detail == null
          ? Center(
              child: async.hasError
                  ? Text('No se pudo cargar: ${async.error}')
                  : const CircularProgressIndicator(),
            )
          : RefreshIndicator(
              color: AppColors.textPrimary,
              backgroundColor: AppColors.surfaceHigh,
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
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
                      onTap: (line) => openEditTransaction(
                        context,
                        asset: asset,
                        movement: line.movement,
                      ),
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

  Future<void> _setWatched(AssetQuote quote, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(watchlistActionsProvider).set(quote, on: on);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceHigh,
          content: Text(
            on
                ? '${quote.asset.symbol} agregado a favoritos'
                : '${quote.asset.symbol} quitado de favoritos',
            style: AppTextStyles.body,
          ),
        ),
      );
  }

  /// Pull-to-refresh: this asset's price and chart.
  Future<void> _refresh() async {
    final error = await ref
        .read(marketRefreshProvider.notifier)
        .refreshAsset(widget.asset);
    await ref.read(
      assetDetailProvider((
        scope: widget.scope,
        asset: widget.asset,
        range: _range,
      )).future,
    );
    if (error == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceHigh,
          content: Text(error, style: AppTextStyles.body),
        ),
      );
  }
}

/// Adds the asset to the favorites or removes it (R-34). Disabled while
/// the state or the price is loading.
class _StarButton extends StatelessWidget {
  const _StarButton({required this.watched, required this.onPressed});

  final bool? watched;
  final ValueChanged<bool>? onPressed;

  @override
  Widget build(BuildContext context) {
    final on = watched ?? false;
    final tap = onPressed;
    return IconButton(
      tooltip: on ? 'Quitar de favoritos' : 'Agregar a favoritos',
      icon: Icon(
        on ? Icons.star : Icons.star_outline,
        color: on ? AppColors.favorite : AppColors.textPrimary,
      ),
      onPressed: watched == null || tap == null ? null : () => tap(!on),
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
    required this.onTap,
  });

  final List<MovementLine> lines;
  final ValueChanged<MovementLine> onTap;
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
          onTap: () => onTap(lines[i]),
        ),
      ],
    ],
  );
}
