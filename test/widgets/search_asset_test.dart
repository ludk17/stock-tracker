import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/app.dart';
import 'package:stocks_tracker/data/market/market_search.dart';
import 'package:stocks_tracker/data/market/quote_provider.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/features/search/search_providers.dart';
import 'package:stocks_tracker/features/transaction/asset_picker_screen.dart';

import '../support/test_app.dart';

/// A US provider that knows one asset the database has never seen.
class _FakeUs implements QuoteProvider {
  @override
  Market get market => Market.us;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async => const {};

  @override
  Future<List<AssetQuote>> search(String query) async => [
    if ('nvidia'.contains(query.toLowerCase()) || query.toUpperCase() == 'NVDA')
      AssetQuote(
        const Asset(
          symbol: 'NVDA',
          name: 'Nvidia Corp',
          market: Market.us,
          kind: AssetKind.stock,
          currency: 'USD',
        ),
        Decimal.parse('181.25'),
      ),
  ];
}

class _FailingBvl implements QuoteProvider {
  @override
  Market get market => Market.bvl;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async => const {};

  @override
  Future<List<AssetQuote>> search(String query) async =>
      throw const ProviderException('No se pudo consultar la BVL');
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('search finds a new asset and opens its detail', (tester) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(db),
          marketSearchProvider.overrideWithValue(
            MarketSearch([_FakeUs(), _FailingBvl()]),
          ),
        ],
        child: const StocksTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Registrar operación'), findsNothing);
    await tester.tap(find.byTooltip('Buscar activo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nvid');
    await tester.pump(AssetPickerScreen.debounce);
    await tester.pumpAndSettle();

    expect(find.text('No se pudo consultar la BVL'), findsOneWidget);
    await tester.tap(find.textContaining('Nvidia Corp').first);
    await tester.pumpAndSettle();

    expect(find.text('NVDA'), findsWidgets);
    expect(find.byTooltip('Registrar operación'), findsOneWidget);
  });
}
