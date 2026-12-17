import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/app.dart';
import 'package:stocks_tracker/data/db/database.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/data/market/market_search.dart';
import 'package:stocks_tracker/data/market/quote_provider.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/features/search/search_providers.dart';
import 'package:stocks_tracker/features/transaction/asset_picker_screen.dart';
import 'package:stocks_tracker/features/watchlist/widgets/watch_tile.dart';

import '../support/test_app.dart';

const nvda = Asset(
  symbol: 'NVDA',
  name: 'Nvidia Corp',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);

class _FakeUs implements QuoteProvider {
  @override
  Market get market => Market.us;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async => const {};

  @override
  Future<List<AssetQuote>> search(String query) async => [
    if (query.toUpperCase() == 'NVDA')
      AssetQuote(nvda, Decimal.parse('181.25')),
  ];
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<AppDatabase> open(WidgetTester tester) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(db),
          marketSearchProvider.overrideWithValue(MarketSearch([_FakeUs()])),
        ],
        child: const StocksTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    return db;
  }

  testWidgets('the search adds a favorite and its star removes it', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Todavía no tienes favoritos.'), findsOneWidget);

    await tester.tap(find.text('Buscar activo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'NVDA');
    await tester.pump(AssetPickerScreen.debounce);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Nvidia Corp').first);
    await tester.pumpAndSettle();

    expect(find.text('NVDA agregado a favoritos'), findsOneWidget);
    expect(find.byType(WatchTile), findsOneWidget);
    expect(find.text('\$181.25'), findsOneWidget);

    await tester.tap(find.byType(WatchTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Quitar de favoritos'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Agregar a favoritos'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes favoritos.'), findsOneWidget);
  });

  testWidgets('a swipe removes a favorite and undo brings it back', (
    tester,
  ) async {
    final db = await open(tester);
    await DbPortfolioRepository(
      db,
    ).watch(AssetQuote(nvda, Decimal.parse('181.25')));
    // Pull to refresh reloads the list.
    await tester.fling(
      find.text('Favoritos').first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsOneWidget);

    await tester.drag(find.byType(WatchTile), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsNothing);
    expect(find.text('NVDA quitado de favoritos'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.byType(WatchTile), findsOneWidget);
  });
}
