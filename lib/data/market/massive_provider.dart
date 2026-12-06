import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;

import 'quote_provider.dart';

/// Massive (formerly Polygon.io) refused for going over the free plan's
/// 5 requests a minute.
class RateLimitedException extends ProviderException {
  const RateLimitedException() : super('Massive: límite de consultas');
}

/// Price history of US stocks and ETFs from Massive's aggregates. The free
/// Basic plan covers 2 years of history at 5 requests a minute; its key is
/// typed by the user in Ajustes and sent in a header, not in the URL.
class MassiveProvider {
  MassiveProvider(this._client, this._apiKey);

  static const host = 'api.massive.com';

  final http.Client _client;
  final Future<String?> Function() _apiKey;

  Future<bool> hasKey() async => ((await _apiKey())?.trim() ?? '').isNotEmpty;

  /// Bars of [symbol] from [from] to [to] (whole days, New York dates).
  /// Prices are not split- or dividend-adjusted, to match the trades as they
  /// happened. [timespan] is `day` or `hour`.
  Future<List<({DateTime start, Decimal close})>> bars(
    String symbol, {
    required String timespan,
    required DateTime from,
    required DateTime to,
  }) async {
    final key = (await _apiKey())?.trim() ?? '';
    if (key.isEmpty) throw const ProviderException('Falta la key de Massive');
    final path =
        '/v2/aggs/ticker/${Uri.encodeComponent(symbol)}/range/1/$timespan/'
        '${_day(from)}/${_day(to)}';
    final http.Response res;
    try {
      res = await _client
          .get(
            Uri.https(host, path, {
              'adjusted': 'false',
              'sort': 'asc',
              'limit': '50000',
            }),
            headers: {'Authorization': 'Bearer $key'},
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ProviderException('No se pudo conectar con Massive');
    }
    switch (res.statusCode) {
      case 200:
        return parseBars(res.body);
      case 401:
        throw const ProviderException('La API key de Massive no es válida');
      case 403:
        throw const ProviderException('Massive: tu plan no incluye ese dato');
      case 429:
        throw const RateLimitedException();
      default:
        throw ProviderException('Massive respondió ${res.statusCode}');
    }
  }

  static List<({DateTime start, Decimal close})> parseBars(String body) {
    final json = jsonDecode(body);
    final rows = json is Map<String, dynamic> ? json['results'] : null;
    if (rows is! List) return const [];
    return [
      for (final r in rows)
        if (r case {'t': final int t, 'c': final Object c})
          if (decimalFromJson(c) case final close? when close > Decimal.zero)
            (
              start: DateTime.fromMillisecondsSinceEpoch(t, isUtc: true),
              close: close,
            ),
    ];
  }

  static String _day(DateTime d) {
    final u = d.toUtc();
    return '${u.year.toString().padLeft(4, '0')}-'
        '${u.month.toString().padLeft(2, '0')}-${u.day.toString().padLeft(2, '0')}';
  }
}
