import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/app.dart';
import 'package:stocks_tracker/data/db/db_portfolio_repository.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> openSheet(WidgetTester tester) async {
    await tester.ensureVisible(find.byTooltip('Nuevo portafolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nuevo portafolio'));
    await tester.pumpAndSettle();
  }

  testWidgets('creating a portfolio selects it and shows the empty state', (
    tester,
  ) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: const StocksTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await openSheet(tester);
    expect(find.text('Nuevo portafolio'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Largo plazo');
    await tester.pump();
    await tester.tap(find.text('Crear portafolio'));
    await tester.pumpAndSettle();

    expect(find.text('Largo plazo'), findsOneWidget);
    expect(find.text('Largo plazo todavía no tiene activos.'), findsOneWidget);
    expect((await DbPortfolioRepository(db).portfolios()).map((p) => p.name), [
      'Principal',
      'Largo plazo',
    ]);
  });

  testWidgets('a duplicate name shows an error and keeps the sheet open', (
    tester,
  ) async {
    phoneView(tester);
    final db = memoryDb();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(db),
        child: const StocksTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await openSheet(tester);
    await tester.enterText(find.byType(TextField), 'principal');
    await tester.pump();
    await tester.tap(find.text('Crear portafolio'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ya existe un portafolio llamado "principal".'),
      findsOneWidget,
    );
  });
}
