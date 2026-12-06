import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/models.dart';
import 'quote_provider.dart';

/// USD/PEN from the BCRP statistics API (official, free, no key). The
/// default series is `PD04640PD`, the SBS sell rate (D-10). The BCRP
/// publishes with a 1–2 day lag and marks days without data as "n.d.", so
/// the latest available value is used.
class BcrpFxProvider {
  BcrpFxProvider(this._client, {this.series = 'PD04640PD'});

  final http.Client _client;
  final String series;

  /// The latest published rate, looking back two weeks.
  Future<FxRate> latest(DateTime now) async {
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final from = now.subtract(const Duration(days: 15));
    final uri = Uri.https(
      'estadisticas.bcrp.gob.pe',
      '/estadisticas/series/api/$series/json/${day(from)}/${day(now)}',
    );
    final http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ProviderException('No se pudo conectar con el BCRP');
    }
    if (res.statusCode != 200) {
      throw ProviderException('El BCRP respondió ${res.statusCode}');
    }
    final rate = parseLatest(utf8.decode(res.bodyBytes));
    if (rate == null) {
      throw const ProviderException(
        'El BCRP no tiene tipo de cambio en los últimos días',
      );
    }
    return rate;
  }

  static const _months = {
    'Ene': 1,
    'Feb': 2,
    'Mar': 3,
    'Abr': 4,
    'May': 5,
    'Jun': 6,
    'Jul': 7,
    'Ago': 8,
    'Set': 9,
    'Sep': 9,
    'Oct': 10,
    'Nov': 11,
    'Dic': 12,
  };

  /// The last period with a number. Periods are named like "04.Dic.26".
  static FxRate? parseLatest(String body) {
    final json = jsonDecode(body);
    final periods = json is Map<String, dynamic> ? json['periods'] : null;
    if (periods is! List) return null;
    for (final p in periods.reversed.whereType<Map<String, dynamic>>()) {
      final values = p['values'];
      final name = p['name'];
      if (values is! List || values.isEmpty || name is! String) continue;
      final rate = decimalFromJson(values.first);
      final date = _parseDate(name);
      if (rate == null || rate <= Decimal.zero || date == null) continue;
      return FxRate(usdPen: rate, date: date, source: FxSource.bcrp);
    }
    return null;
  }

  static DateTime? _parseDate(String name) {
    final parts = name.split('.');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = _months[parts[1]];
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(2000 + year, month, day);
  }
}
