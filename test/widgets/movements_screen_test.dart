import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/core/theme/app_theme.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/domain/models/models.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/features/movements/movements_screen.dart';

import '../support/test_app.dart';

const aapl = Asset(
  symbol: 'AAPL',
  name: 'Apple Inc',
  market: Market.us,
  kind: AssetKind.stock,
  currency: 'USD',
);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('lists every movement and filters by type', (tester) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final repo = DbPortfolioRepository(db);
      final pid = (await repo.portfolios()).single.id;
      await repo.addCashMovement(
        CashMovement(
          id: 'x',
          portfolioId: pid,
          type: CashMovementType.deposit,
          occurredAt: DateTime(2026, 11, 20),
          currency: 'USD',
          amount: Decimal.parse('1000'),
        ),
      );
      await repo.addMovement(
        aapl,
        AssetMovement.buy(
          id: 'x',
          portfolioId: pid,
          occurredAt: DateTime(2026, 12, 2),
          quantity: Decimal.parse('2'),
          unitPrice: Decimal.parse('200'),
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const MovementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 movimientos'), findsOneWidget);
    expect(find.text('Compra · AAPL'), findsOneWidget);
    expect(find.text('Depósito'), findsOneWidget);
    expect(find.text('Diciembre 2026'), findsOneWidget);
    expect(find.text('Noviembre 2026'), findsOneWidget);

    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('1 movimiento'), findsOneWidget);
    expect(find.text('Compra · AAPL'), findsNothing);

    await tester.tap(find.text('Ventas'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ningún movimiento coincide con los filtros.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Quitar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('2 movimientos'), findsOneWidget);
  });

  testWidgets('tapping a movement opens its form to edit or delete it', (
    tester,
  ) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    final repo = DbPortfolioRepository(db);
    await tester.runAsync(() async {
      final pid = (await repo.portfolios()).single.id;
      await repo.addCashMovement(
        CashMovement(
          id: 'x',
          portfolioId: pid,
          type: CashMovementType.deposit,
          occurredAt: DateTime(2026, 11, 20),
          currency: 'USD',
          amount: Decimal.parse('1000'),
        ),
      );
      await repo.addMovement(
        aapl,
        AssetMovement.buy(
          id: 'x',
          portfolioId: pid,
          occurredAt: DateTime(2026, 12, 2),
          quantity: Decimal.parse('2'),
          unitPrice: Decimal.parse('200'),
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const MovementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Edit the buy: the form comes filled in.
    await tester.tap(find.text('Compra · AAPL'));
    await tester.pumpAndSettle();
    expect(find.text('Editar operación'), findsOneWidget);
    final qty = find.widgetWithText(TextField, '2');
    expect(qty, findsOneWidget);
    await tester.enterText(qty, '3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Cambios guardados'), findsOneWidget);
    expect(find.textContaining('3 ×'), findsOneWidget);

    // Delete the deposit, after confirming.
    await tester.tap(find.text('Depósito'));
    await tester.pumpAndSettle();
    expect(find.text('Editar movimiento'), findsOneWidget);
    await tester.tap(find.byTooltip('Eliminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Movimiento eliminado'), findsOneWidget);
    expect(find.text('1 movimiento'), findsOneWidget);
    expect(find.text('Depósito'), findsNothing);
  });
}
