import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/models.dart';
import 'quote_provider.dart';

/// US stocks and ETFs. `search` finds the symbols, then `quote` (one request
/// per symbol) gets the price of the first [maxQuoted] of them. Prices are
/// cached for [cacheFor] so retyping a query does not spend the free tier
/// (~60 requests/min).
class FinnhubProvider implements QuoteProvider {
  FinnhubProvider(
    this._client,
    this._apiKey, {
    DateTime Function()? now,
    this.cacheFor = const Duration(seconds: 60),
  }) : _now = now ?? DateTime.now;

  static const host = 'finnhub.io';
  static const maxQuoted = 6;

  /// Instrument types kept from the search; the rest (warrants, units,
  /// preferred shares...) are not tracked by the app.
  static const _types = {'Common Stock', 'ETP', 'ADR', 'REIT'};

  final http.Client _client;
  final Future<String?> Function() _apiKey;
  final DateTime Function() _now;
  final Duration cacheFor;

  final _prices = <String, ({Decimal price, DateTime at})>{};

  @override
  Market get market => Market.us;

  /// One request per symbol, one after another, so a large portfolio stays
  /// under the per-minute limit within a 60 s cycle.
  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async {
    if (assets.isEmpty) return const {};
    final key = await _requireKey();
    final out = <String, Quote>{};
    for (final a in assets) {
      final quote = parseFullQuote(
        await _get('quote', {'symbol': a.symbol}, key),
      );
      if (quote == null) continue;
      out[a.id] = quote;
      _prices[a.symbol] = (price: quote.price, at: _now());
    }
    return out;
  }

  Future<String> _requireKey() async {
    final key = (await _apiKey())?.trim() ?? '';
    if (key.isEmpty) {
      throw const ProviderException(
        'Falta la API key de Finnhub (Ajustes) para los precios de EE. UU.',
      );
    }
    return key;
  }

  @override
  Future<List<AssetQuote>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final key = (await _apiKey())?.trim() ?? '';
    if (key.isEmpty) {
      throw const ProviderException(
        'Falta la API key de Finnhub (Ajustes) para buscar en EE. UU.',
      );
    }
    final body = await _get('search', {'q': q, 'exchange': 'US'}, key);
    final assets = parseSearch(body).take(maxQuoted).toList();
    final prices = await Future.wait(assets.map((a) => _price(a.symbol, key)));
    return [
      for (var i = 0; i < assets.length; i++)
        if (prices[i] != null) AssetQuote(assets[i], prices[i]!),
    ];
  }

  Future<Decimal?> _price(String symbol, String key) async {
    final hit = _prices[symbol];
    if (hit != null && _now().difference(hit.at) < cacheFor) return hit.price;
    final body = await _get('quote', {'symbol': symbol}, key);
    final price = parseQuote(body);
    if (price != null) _prices[symbol] = (price: price, at: _now());
    return price;
  }

  Future<String> _get(
    String path,
    Map<String, String> params,
    String key,
  ) async {
    final http.Response res;
    try {
      res = await _client
          .get(
            Uri.https(host, '/api/v1/$path', params),
            headers: {'X-Finnhub-Token': key},
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const ProviderException('No se pudo conectar con Finnhub');
    }
    switch (res.statusCode) {
      case 200:
        return res.body;
      case 401 || 403:
        throw const ProviderException('La API key de Finnhub no es válida');
      case 429:
        throw const ProviderException(
          'Finnhub: límite de consultas alcanzado, espera un minuto',
        );
      default:
        throw ProviderException('Finnhub respondió ${res.statusCode}');
    }
  }

  /// US-listed stocks and ETFs from a `search` response.
  static List<Asset> parseSearch(String body) {
    final json = jsonDecode(body);
    final rows = json is Map<String, dynamic> ? json['result'] : null;
    if (rows is! List) return const [];
    final seen = <String>{};
    return [
      for (final row in rows.whereType<Map<String, dynamic>>())
        if (_types.contains(row['type']) &&
            row['symbol'] is String &&
            seen.add(row['symbol'] as String))
          Asset(
            symbol: row['symbol'] as String,
            name: _titleCase((row['description'] as String?) ?? ''),
            market: Market.us,
            kind: row['type'] == 'ETP' ? AssetKind.etf : AssetKind.stock,
            currency: 'USD',
          ),
    ];
  }

  /// Current price from a `quote` response. Finnhub answers 0 for symbols it
  /// has no price for.
  static Decimal? parseQuote(String body) => parseFullQuote(body)?.price;

  /// Price (`c`), previous close (`pc`) and time (`t`, Unix seconds) from a
  /// `quote` response.
  static Quote? parseFullQuote(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) return null;
    final price = decimalFromJson(json['c']);
    if (price == null || price <= Decimal.zero) return null;
    final previous = decimalFromJson(json['pc']);
    final t = json['t'];
    return Quote(
      price: price,
      previousClose: previous != null && previous > Decimal.zero
          ? previous
          : null,
      quotedAt: t is int && t > 0
          ? DateTime.fromMillisecondsSinceEpoch(t * 1000)
          : DateTime.now(),
    );
  }

  /// "APPLE INC" → "Apple Inc". Short all-caps words that look like
  /// acronyms (ETF, USD, S&P) are kept.
  static String _titleCase(String s) => s
      .split(' ')
      .map((w) {
        if (w.length <= 3 && !RegExp(r'^(INC|CO|THE|AND|OF)$').hasMatch(w)) {
          return w;
        }
        return w.isEmpty ? w : w[0] + w.substring(1).toLowerCase();
      })
      .join(' ');
}
