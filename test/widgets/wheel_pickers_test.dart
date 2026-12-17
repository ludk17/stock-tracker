import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:stocks_tracker/core/theme/app_theme.dart';
import 'package:stocks_tracker/core/widgets/wheel_pickers.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  Future<void> open(
    WidgetTester tester,
    Future<Object?> Function(BuildContext) show,
    void Function(Object?) done,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => done(await show(context)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the date wheels never go past the last day', (tester) async {
    Object? result;
    await open(
      tester,
      (c) => showWheelDatePicker(
        c,
        initial: DateTime(2026, 12, 20, 15, 30),
        last: DateTime(2026, 12, 8, 10),
      ),
      (r) => result = r,
    );
    final picker = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(picker.mode, CupertinoDatePickerMode.date);
    expect(picker.maximumDate, DateTime(2026, 12, 8));
    expect(find.text('Diciembre'), findsWidgets);
    expect(find.text('diciembre'), findsNothing);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2026, 12, 8));
  });

  testWidgets('the time wheels use AM/PM', (tester) async {
    Object? result;
    await open(
      tester,
      (c) =>
          showWheelTimePicker(c, initial: const TimeOfDay(hour: 14, minute: 5)),
      (r) => result = r,
    );
    final picker = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(picker.use24hFormat, isFalse);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 14, minute: 5));
  });
}
