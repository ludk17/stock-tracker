import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/core/theme/app_theme.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';
import 'package:stocks_tracker/domain/models/movements.dart';
import 'package:stocks_tracker/features/cash/cash_screen.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<CashMovementType? Function()> open(
    WidgetTester tester,
    ProviderScope Function(Widget) scope, {
    CashMovementType type = CashMovementType.deposit,
  }) async {
    CashMovementType? saved;
    await tester.pumpWidget(
      scope(
        MaterialApp(
          theme: buildAppTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<CashMovementType>(
                    MaterialPageRoute(builder: (_) => CashScreen(type: type)),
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
    return () => saved;
  }

  testWidgets('a deposit adds cash to the portfolio', (tester) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    final saved = await open(
      tester,
      (child) => ProviderScope(overrides: testOverrides(db), child: child),
    );

    await tester.enterText(find.byType(TextField).first, '1500.50');
    await tester.pumpAndSettle();
    expect(find.text('Cash USD después'), findsOneWidget);
    await tester.tap(find.text('Registrar depósito'));
    await tester.pumpAndSettle();

    expect(saved(), CashMovementType.deposit);
    final cash = await tester.runAsync(() async {
      final repo = DbPortfolioRepository(db);
      return repo.cash((await repo.portfolios()).single.id);
    });
    expect(cash!.single.amount, Decimal.parse('1500.5'));
  });

  testWidgets('an exchange shows the rate and both balances', (tester) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    await open(
      tester,
      (child) => ProviderScope(overrides: testOverrides(db), child: child),
      type: CashMovementType.exchange,
    );

    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), '100');
    await tester.enterText(inputs.at(1), '348');
    await tester.pumpAndSettle();

    expect(find.textContaining('3.48'), findsOneWidget);
    expect(find.text('Cash USD después'), findsOneWidget);
    expect(find.text('Cash PEN después'), findsOneWidget);
    expect(find.text('Quedará en negativo'), findsOneWidget);
  });
}
