import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/performance_chart.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../core/widgets/value_header.dart';
import '../../domain/models/models.dart';
import '../../core/format/labels.dart';
import '../asset_detail/asset_detail_screen.dart';
import '../cash/cash_screen.dart';
import '../market/market_data_providers.dart';
import '../movements/movements_screen.dart';
import '../transaction/asset_picker_screen.dart';
import '../transaction/transaction_screen.dart';
import 'portfolio_providers.dart';
import 'widgets/cash_summary.dart';
import 'widgets/create_portfolio_sheet.dart';
import 'widgets/holdings_list.dart';

/// The same screen serves "Todos" and each portfolio: only the scope changes.
class PortfolioOverviewScreen extends ConsumerStatefulWidget {
  const PortfolioOverviewScreen({super.key});

  @override
  ConsumerState<PortfolioOverviewScreen> createState() =>
      _PortfolioOverviewScreenState();
}

class _PortfolioOverviewScreenState
    extends ConsumerState<PortfolioOverviewScreen> {
  PricePoint? _scrub;

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider).value ?? const [];
    final scope = ref.watch(selectedScopeProvider);
    final range = ref.watch(selectedRangeProvider);
    final overviewAsync = ref.watch(overviewProvider);
    final overview = overviewAsync.value;
    final logoOf = ref.watch(logoOfProvider);

    final scopes = <PortfolioScope>[
      const AllPortfolios(),
      for (final p in portfolios) SinglePortfolio(p.id),
    ];
    String scopeLabel(PortfolioScope s) => switch (s) {
      AllPortfolios() => 'Todos',
      SinglePortfolio(:final portfolioId) =>
        portfolios
                .where((p) => p.id == portfolioId)
                .map((p) => p.name)
                .firstOrNull ??
            '',
    };
    final scopeName = scopeLabel(scope);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.textPrimary,
          backgroundColor: AppColors.surfaceHigh,
          onRefresh: () async {
            await ref.read(marketRefreshProvider.notifier).refresh(force: true);
            await ref.read(overviewProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Portafolio',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Movimientos',
                        icon: const Icon(Icons.receipt_long_outlined, size: 26),
                        color: AppColors.textPrimary,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                MovementsScreen(initialScope: scope),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Buscar activo',
                        icon: const Icon(Icons.search, size: 28),
                        color: AppColors.textPrimary,
                        onPressed: () => _searchAsset(scope),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SegmentedChips<PortfolioScope>(
                  items: scopes,
                  selected: scope,
                  labelOf: scopeLabel,
                  onChanged: (s) {
                    setState(() => _scrub = null);
                    ref.read(selectedScopeProvider.notifier).select(s);
                  },
                  trailing: AddChip(
                    tooltip: 'Nuevo portafolio',
                    onTap: _createPortfolio,
                  ),
                ),
              ),
              if (overview == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: overviewAsync.hasError
                        ? Text('No se pudo cargar: ${overviewAsync.error}')
                        : const CircularProgressIndicator(),
                  ),
                )
              else
                SliverList.list(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: ValueHeader(
                        data: ValueHeaderData.fromSeries(
                          series: overview.history,
                          current: overview.totalValueUsd,
                          range: range,
                          scrub: _scrub,
                          netFlows: overview.netFlowsUsd,
                        ),
                      ),
                    ),
                    if (overview.history.length < 2)
                      const ChartPlaceholder(
                        message:
                            'Deposita cash o registra una compra y aquí verás '
                            'cómo evoluciona tu portafolio.',
                      )
                    else
                      PerformanceChart(
                        points: overview.history,
                        change: ValueHeaderData.fromSeries(
                          series: overview.history,
                          current: overview.totalValueUsd,
                          range: range,
                          netFlows: overview.netFlowsUsd,
                        ).changeAmount,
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
                        selected: range,
                        labelOf: (r) => r.label,
                        size: ChipsSize.compact,
                        onChanged: (r) {
                          setState(() => _scrub = null);
                          ref.read(selectedRangeProvider.notifier).select(r);
                        },
                      ),
                    ),
                    Padding(
                      padding: AppSpacing.screenPadding,
                      child: CashSummary(
                        totalUsd: overview.cashUsd,
                        balances: overview.cashByCurrency,
                        onTap: () => openCashOperation(
                          context,
                          portfolioId: switch (scope) {
                            SinglePortfolio(:final portfolioId) => portfolioId,
                            AllPortfolios() => null,
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Padding(
                      padding: AppSpacing.screenPadding,
                      child: HoldingsList(
                        holdings: overview.holdings,
                        logoOf: logoOf,
                        emptyMessage: scope is SinglePortfolio
                            ? '$scopeName todavía no tiene activos.'
                            : 'Todavía no tienes activos.',
                        onAdd: () => openTransaction(
                          context,
                          portfolioId: switch (scope) {
                            SinglePortfolio(:final portfolioId) => portfolioId,
                            AllPortfolios() => null,
                          },
                        ),
                        onTap: (h) => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AssetDetailScreen(asset: h.asset, scope: scope),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: _PricesStatus(
                        updatedAt: overview.pricesUpdatedAt,
                        status: ref.watch(marketRefreshProvider),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createPortfolio() async {
    final created = await showCreatePortfolioSheet(
      context,
      create: ref.read(portfolioRepositoryProvider).createPortfolio,
    );
    if (created == null || !mounted) return;
    ref.invalidate(portfoliosProvider);
    await ref.read(portfoliosProvider.future);
    setState(() => _scrub = null);
    ref
        .read(selectedScopeProvider.notifier)
        .select(SinglePortfolio(created.id));
  }

  Future<void> _searchAsset(PortfolioScope scope) async {
    final picked = await Navigator.of(context).push<AssetQuote>(
      MaterialPageRoute(
        builder: (_) => const AssetPickerScreen(title: 'Buscar activo'),
      ),
    );
    if (picked == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssetDetailScreen(asset: picked.asset, scope: scope),
      ),
    );
  }
}

/// "Precios 10:42" and the markets that could not be refreshed (R-61).
class _PricesStatus extends StatelessWidget {
  const _PricesStatus({required this.updatedAt, required this.status});

  final DateTime? updatedAt;
  final RefreshStatus status;

  @override
  Widget build(BuildContext context) {
    final at = updatedAt;
    final lines = [
      if (status.running)
        'Actualizando precios…'
      else if (at != null)
        'Precios ${_when(at)}',
      for (final e in status.errors.entries)
        '${marketLabel(e.key)}: ${e.value}',
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              l,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  static String _when(DateTime t) {
    final now = DateTime.now();
    final sameDay =
        t.year == now.year && t.month == now.month && t.day == now.day;
    return sameDay ? formatTime(t) : formatDateTime(t);
  }
}
