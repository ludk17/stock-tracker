import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/filter_pill.dart';
import '../../core/widgets/movement_tile.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../domain/models/ledger.dart';
import '../../domain/models/models.dart';
import '../cash/cash_screen.dart';
import '../portfolio/portfolio_providers.dart';
import '../transaction/transaction_screen.dart';
import 'movements_providers.dart';

String kindFilterLabel(KindFilter k) => switch (k) {
  KindFilter.all => 'Todos',
  KindFilter.buys => 'Compras',
  KindFilter.sells => 'Ventas',
  KindFilter.dividends => 'Dividendos',
  KindFilter.cash => 'Cash',
};

/// Every movement (trades and cash) of one portfolio or all of them, newest
/// first, filterable by type, currency, asset and dates (R-24).
class MovementsScreen extends ConsumerStatefulWidget {
  const MovementsScreen({super.key, this.initialScope = const AllPortfolios()});

  final PortfolioScope initialScope;

  @override
  ConsumerState<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends ConsumerState<MovementsScreen> {
  late PortfolioScope _scope = widget.initialScope;
  MovementFilter _filter = const MovementFilter();

  /// Keeps the last list on screen while another scope loads.
  MovementHistory? _last;

  @override
  Widget build(BuildContext context) {
    final portfolios = ref.watch(portfoliosProvider).value ?? const [];
    final async = ref.watch(movementHistoryProvider(_scope));
    final history = async.value ?? _last;
    if (async.value != null) _last = async.value;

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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text('Movimientos', style: AppTextStyles.bodyStrong),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SegmentedChips<PortfolioScope>(
              items: scopes,
              selected: _scope,
              labelOf: scopeLabel,
              onChanged: (s) => setState(() => _scope = s),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: SegmentedChips<KindFilter>(
                items: KindFilter.values,
                selected: _filter.kind,
                labelOf: kindFilterLabel,
                size: ChipsSize.compact,
                onChanged: (k) =>
                    setState(() => _filter = _filter.copyWith(kind: k)),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          if (history != null) SliverToBoxAdapter(child: _filterPills(history)),
          if (history == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: async.hasError
                    ? Text('No se pudo cargar: ${async.error}')
                    : const CircularProgressIndicator(),
              ),
            )
          else
            ..._list(history, scopeIsAll: _scope is AllPortfolios),
        ],
      ),
    );
  }

  Widget _filterPills(MovementHistory history) {
    final from = _filter.from;
    final to = _filter.to;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.screenPadding,
      child: Row(
        children: [
          FilterPill(
            label: 'Moneda',
            value: _filter.currency,
            onTap: () => _pickCurrency(history),
            onClear: () => setState(
              () => _filter = _filter.copyWith(currency: () => null),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterPill(
            label: 'Activo',
            value: _filter.asset?.symbol,
            onTap: () => _pickAsset(history),
            onClear: () =>
                setState(() => _filter = _filter.copyWith(asset: () => null)),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterPill(
            label: 'Fechas',
            value: from == null || to == null
                ? null
                : formatDateRange(from, to),
            onTap: () => _pickDates(history),
            onClear: () =>
                setState(() => _filter = _filter.copyWith(dates: () => null)),
          ),
        ],
      ),
    );
  }

  List<Widget> _list(MovementHistory history, {required bool scopeIsAll}) {
    if (history.entries.isEmpty) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: _Empty(message: 'Todavía no hay movimientos.'),
        ),
      ];
    }
    final entries = _filter.apply(history.entries);
    if (entries.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _Empty(
            message: 'Ningún movimiento coincide con los filtros.',
            action: 'Quitar filtros',
            onAction: () => setState(() => _filter = const MovementFilter()),
          ),
        ),
      ];
    }

    // A month header before the first entry of each month.
    final rows = <Object>[];
    DateTime? month;
    for (final e in entries) {
      final m = DateTime(e.occurredAt.year, e.occurredAt.month);
      if (m != month) {
        rows.add(m);
        month = m;
      }
      rows.add(e);
    }

    String? portfolioOf(LedgerEntry e) =>
        scopeIsAll ? history.portfolioNames[e.portfolioId] : null;

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            entries.length == 1
                ? '1 movimiento'
                : '${entries.length} movimientos',
            style: AppTextStyles.caption,
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, i) {
            final row = rows[i];
            if (row is DateTime) return _MonthHeader(month: row);
            final entry = row as LedgerEntry;
            final tile = switch (entry) {
              TradeEntry(:final asset, :final line) => MovementTile(
                line: line,
                currency: asset.currency,
                crypto: asset.market == Market.crypto,
                symbol: asset.symbol,
                portfolioName: portfolioOf(entry),
                onTap: () => openEditTransaction(
                  context,
                  asset: asset,
                  movement: line.movement,
                ),
              ),
              CashEntry(:final movement) => CashMovementTile(
                movement: movement,
                portfolioName: portfolioOf(entry),
                onTap: () => openEditCash(context, movement),
              ),
            };
            // No divider right after a month header.
            if (rows[i - 1] is DateTime) return tile;
            return Column(
              children: [
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.divider,
                ),
                tile,
              ],
            );
          },
        ),
      ),
    ];
  }

  Future<void> _pickCurrency(MovementHistory history) async {
    final picked = await _pick<String>(
      title: 'Moneda',
      options: history.currencies,
      selected: _filter.currency,
      labelOf: (c) => c,
    );
    if (picked == null) return;
    setState(() => _filter = _filter.copyWith(currency: () => picked));
  }

  Future<void> _pickAsset(MovementHistory history) async {
    final picked = await _pick<Asset>(
      title: 'Activo',
      options: history.assets,
      selected: _filter.asset,
      labelOf: (a) => a.symbol,
      subtitleOf: (a) => '${a.name} · ${marketLabel(a.market)}',
    );
    if (picked == null) return;
    setState(() => _filter = _filter.copyWith(asset: () => picked));
  }

  Future<void> _pickDates(MovementHistory history) async {
    final now = DateTime.now();
    final oldest = history.entries.isEmpty
        ? now
        : history.entries.last.occurredAt;
    final from = _filter.from;
    final to = _filter.to;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(oldest.year, oldest.month, oldest.day),
      lastDate: now,
      initialDateRange: from == null || to == null
          ? null
          : DateTimeRange(start: from, end: to),
      helpText: 'Rango de fechas',
    );
    if (range == null || !mounted) return;
    setState(
      () => _filter = _filter.copyWith(
        dates: () => (from: range.start, to: range.end),
      ),
    );
  }

  /// A bottom sheet with one option per row. Returns the one tapped.
  Future<T?> _pick<T>({
    required String title,
    required List<T> options,
    required T? selected,
    required String Function(T) labelOf,
    String Function(T)? subtitleOf,
  }) => showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(title, style: AppTextStyles.title),
            ),
            for (final o in options)
              ListTile(
                title: Text(labelOf(o), style: AppTextStyles.bodyStrong),
                subtitle: subtitleOf == null
                    ? null
                    : Text(
                        subtitleOf(o),
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                trailing: o == selected
                    ? const Icon(Icons.check_rounded, color: AppColors.accent)
                    : null,
                onTap: () => Navigator.of(context).pop(o),
              ),
          ],
        ),
      ),
    ),
  );
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final label = formatMonth(month);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.xs),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label[0].toUpperCase() + label.substring(1),
          style: AppTextStyles.title.copyWith(fontSize: 18),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.message, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          message,
          style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...[
          const SizedBox(height: AppSpacing.md),
          TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ],
    ),
  );
}
