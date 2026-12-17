import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/core/theme/app_theme.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/features/transaction/transaction_screen.dart';

import '../support/test_app.dart';

Decimal d(String s) => Decimal.parse(s);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('a sell previews total, realized gain and cash, then saves', (
    tester,
  ) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DbPortfolioRepository(db);
    const aapl = Asset(
      symbol: 'AAPL',
      name: 'Apple Inc',
      market: Market.us,
      kind: AssetKind.stock,
      currency: 'USD',
    );
    late String pid;
    late AssetQuote quote;
    await tester.runAsync(() async {
      pid = (await repo.portfolios()).single.id;
      await repo.addMovement(
        aapl,
        AssetMovement.buy(
          id: 'x',
          portfolioId: pid,
          occurredAt: DateTime(2026, 11, 1),
          quantity: d('25'),
          unitPrice: d('200'),
        ),
      );
      quote = AssetQuote(aapl, d('230'));
      await repo.registerAsset(quote);
    });
    MovementType? saved;

    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<MovementType>(
                    MaterialPageRoute(
                      builder: (_) => TransactionScreen(
                        initial: quote,
                        type: MovementType.sell,
                        portfolioId: pid,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Quantity, unit price (prefilled), commission.
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), '5');
    await tester.enterText(inputs.at(2), '1');
    await tester.pumpAndSettle();

    expect(find.text('Total a recibir'), findsOneWidget);
    expect(find.text('Ganancia realizada'), findsOneWidget);
    expect(find.text('Cash después'), findsOneWidget);

    await tester.tap(find.text('Registrar venta'));
    await tester.pumpAndSettle();
    expect(saved, MovementType.sell);

    final held = await tester.runAsync(
      () async => (await repo.movementsOf(pid, aapl)).length,
    );
    expect(held, 2);
  });

  testWidgets('a dividend is typed as gross and tax; the net is computed', (
    tester,
  ) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DbPortfolioRepository(db);
    const aapl = Asset(
      symbol: 'AAPL',
      name: 'Apple Inc',
      market: Market.us,
      kind: AssetKind.stock,
      currency: 'USD',
    );
    late String pid;
    await tester.runAsync(() async {
      pid = (await repo.portfolios()).single.id;
      await repo.registerAsset(AssetQuote(aapl, d('230')));
    });
    MovementType? saved;

    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<MovementType>(
                    MaterialPageRoute(
                      builder: (_) => TransactionScreen(
                        initial: AssetQuote(aapl, d('230')),
                        type: MovementType.dividend,
                        portfolioId: pid,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Total bruto'), findsOneWidget);
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), '10');
    await tester.enterText(inputs.at(1), '12');
    await tester.pumpAndSettle();
    expect(
      find.text('El impuesto debe ser menor que el bruto.'),
      findsOneWidget,
    );

    await tester.enterText(inputs.at(1), '3');
    await tester.pumpAndSettle();
    expect(find.text('El impuesto debe ser menor que el bruto.'), findsNothing);
    expect(find.text(r'$7.00'), findsWidgets); // Neto in the summary

    await tester.tap(find.text('Registrar dividendo'));
    await tester.pumpAndSettle();
    expect(saved, MovementType.dividend);
    final div = await tester.runAsync(
      () async => (await repo.movementsOf(pid, aapl)).single,
    );
    expect(div!.netAmount, d('7'));
    expect(div.taxWithheld, d('3'));
  });
}
