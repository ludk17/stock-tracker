import '../../domain/models/models.dart';
import '../../domain/models/movements.dart';
import '../db/database.dart';
import '../db/market_store.dart';
import '../portfolio_repository.dart';
import 'delta_csv.dart';

/// What an import will do, for the user to confirm.
class DeltaPreview {
  const DeltaPreview({
    required this.plan,
    required this.fingerprint,
    required this.portfolios,
    required this.defaultPortfolioId,
    required this.withData,
    required this.alreadyImported,
  });

  final DeltaPlan plan;
  final String fingerprint;

  /// Where it can go; [defaultPortfolioId] ("Principal") is preselected.
  final List<Portfolio> portfolios;
  final String defaultPortfolioId;

  /// Ids of the portfolios that already have movements: the import adds to
  /// them.
  final Set<String> withData;

  /// This same file was imported before: importing it again duplicates it.
  final bool alreadyImported;

  int get buys =>
      plan.count<PlannedTrade>((p) => p.movement.type == MovementType.buy);
  int get sells =>
      plan.count<PlannedTrade>((p) => p.movement.type == MovementType.sell);
  int get dividends =>
      plan.count<PlannedTrade>((p) => p.movement.type == MovementType.dividend);
  int get cashMovements => plan.count<PlannedCash>((_) => true);
}

/// Imports a Delta export into one portfolio, "Principal" by default.
class DeltaImporter {
  DeltaImporter(this._repo, this._store);

  final PortfolioRepository _repo;
  final MarketStore _store;

  Future<DeltaPreview> preview(String csv) async {
    final plan = DeltaCsv.parse(csv);
    final fingerprint = _fnv1a(csv);
    final portfolios = await _repo.portfolios();
    final withData = <String>{};
    for (final p in portfolios) {
      final o = await _repo.overview(SinglePortfolio(p.id), ChartRange.all);
      if (o.history.isNotEmpty) withData.add(p.id);
    }
    return DeltaPreview(
      plan: plan,
      fingerprint: fingerprint,
      portfolios: portfolios,
      defaultPortfolioId: portfolios
          .firstWhere(
            (p) =>
                p.name.toLowerCase() ==
                AppDatabase.defaultPortfolio.toLowerCase(),
            orElse: () => portfolios.first,
          )
          .id,
      withData: withData,
      alreadyImported: await _store.setting(_key(fingerprint)) != null,
    );
  }

  /// Imports everything into [portfolioId], all or nothing.
  Future<void> run(DeltaPreview preview, String portfolioId) async {
    final trades = <({Asset asset, AssetMovement movement})>[];
    final cash = <CashMovement>[];
    for (final p in preview.plan.movements) {
      switch (p) {
        case PlannedTrade(:final asset, :final movement):
          trades.add((
            asset: asset,
            movement: _withPortfolio(movement, portfolioId),
          ));
        case PlannedCash(:final movement):
          cash.add(
            CashMovement(
              id: movement.id,
              portfolioId: portfolioId,
              type: movement.type,
              occurredAt: movement.occurredAt,
              currency: movement.currency,
              amount: movement.amount,
              counterCurrency: movement.counterCurrency,
              counterAmount: movement.counterAmount,
              note: movement.note,
            ),
          );
      }
    }
    await _repo.importMovements(trades: trades, cash: cash);
    await _store.setSetting(
      _key(preview.fingerprint),
      DateTime.now().toIso8601String(),
    );
  }

  static AssetMovement _withPortfolio(AssetMovement m, String pid) =>
      switch (m.type) {
        MovementType.buy => AssetMovement.buy(
          id: m.id,
          portfolioId: pid,
          occurredAt: m.occurredAt,
          quantity: m.quantity,
          unitPrice: m.unitPrice,
          fee: m.fee,
          note: m.note,
        ),
        MovementType.sell => AssetMovement.sell(
          id: m.id,
          portfolioId: pid,
          occurredAt: m.occurredAt,
          quantity: m.quantity,
          unitPrice: m.unitPrice,
          fee: m.fee,
          note: m.note,
        ),
        MovementType.dividend => AssetMovement.dividend(
          id: m.id,
          portfolioId: pid,
          occurredAt: m.occurredAt,
          netAmount: m.netAmount,
          taxWithheld: m.taxWithheld,
          note: m.note,
        ),
      };

  static String _key(String fingerprint) => 'import:delta:$fingerprint';

  /// FNV-1a (32 bits) of the file: identifies it without storing it.
  static String _fnv1a(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }
}
