import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';

/// Picks a day with iOS-style wheels (day, month and year) in a bottom
/// sheet, up to [last]. Returns null if dismissed without tapping "Listo".
Future<DateTime?> showWheelDatePicker(
  BuildContext context, {
  required DateTime initial,
  DateTime? first,
  DateTime? last,
}) {
  final max = last ?? DateTime.now();
  final maxDay = DateTime(max.year, max.month, max.day);
  final min = first ?? DateTime(2000);
  var day = DateTime(initial.year, initial.month, initial.day);
  if (day.isAfter(maxDay)) day = maxDay;
  if (day.isBefore(min)) day = min;
  var picked = day;
  return _showWheelSheet<DateTime>(
    context,
    title: 'Fecha',
    result: () => picked,
    picker: CupertinoDatePicker(
      mode: CupertinoDatePickerMode.date,
      dateOrder: DatePickerDateOrder.dmy,
      initialDateTime: day,
      minimumDate: min,
      maximumDate: maxDay,
      minimumYear: min.year,
      maximumYear: maxDay.year,
      onDateTimeChanged: (t) => picked = DateTime(t.year, t.month, t.day),
    ),
  );
}

/// Picks a time with iOS-style wheels (hour, minute and AM/PM) in a bottom
/// sheet. Returns null if dismissed without tapping "Listo".
Future<TimeOfDay?> showWheelTimePicker(
  BuildContext context, {
  required TimeOfDay initial,
}) {
  var picked = initial;
  return _showWheelSheet<TimeOfDay>(
    context,
    title: 'Hora',
    result: () => picked,
    picker: CupertinoDatePicker(
      mode: CupertinoDatePickerMode.time,
      use24hFormat: false,
      initialDateTime: DateTime(2000, 1, 1, initial.hour, initial.minute),
      onDateTimeChanged: (t) =>
          picked = TimeOfDay(hour: t.hour, minute: t.minute),
    ),
  );
}

/// A bottom sheet with a title, a "Listo" button and the wheels below.
Future<T?> _showWheelSheet<T>(
  BuildContext context, {
  required String title,
  required T Function() result,
  required Widget picker,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: AppColors.surface,
  builder: (context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.sm,
            0,
          ),
          child: Row(
            children: [
              Text(title, style: AppTextStyles.bodyStrong),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(result()),
                child: const Text(
                  'Listo',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 216,
          child: CupertinoTheme(
            data: const CupertinoThemeData(
              brightness: Brightness.dark,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                ),
              ),
            ),
            child: Localizations.override(
              context: context,
              delegates: const [_CapitalizedMonthsEs.delegate],
              child: picker,
            ),
          ),
        ),
      ],
    ),
  ),
);

/// Spanish wheels with "Diciembre" instead of "diciembre".
class _CapitalizedMonthsEs extends CupertinoLocalizationEs {
  _CapitalizedMonthsEs()
    : super(
        fullYearFormat: DateFormat.y('es'),
        dayFormat: DateFormat.d('es'),
        weekdayFormat: DateFormat.E('es'),
        mediumDateFormat: DateFormat.MMMEd('es'),
        singleDigitHourFormat: DateFormat('HH', 'es'),
        singleDigitMinuteFormat: DateFormat.m('es'),
        doubleDigitMinuteFormat: DateFormat('mm', 'es'),
        singleDigitSecondFormat: DateFormat.s('es'),
        decimalFormat: NumberFormat.decimalPattern('es'),
      );

  static const delegate = _CapitalizedMonthsDelegate();

  @override
  String datePickerMonth(int monthIndex) {
    final month = super.datePickerMonth(monthIndex);
    return month[0].toUpperCase() + month.substring(1);
  }
}

class _CapitalizedMonthsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CapitalizedMonthsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'es';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(_CapitalizedMonthsEs());

  @override
  bool shouldReload(_CapitalizedMonthsDelegate old) => false;
}
