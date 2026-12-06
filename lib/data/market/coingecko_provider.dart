import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/models.dart';
import 'quote_provider.dart';

/// Crypto. `search` finds coins (ordered by market cap), then one
/// `simple/price` request prices all of them. Works without a key at a low
/// rate limit; a free Demo key raises it.
class CoinGeckoProvider implements QuoteProvider {
  CoinGeckoProvider(this._client, this._apiKey);

  static const host = 'api.coingecko.com';
  static const maxResults = 10;

  final http.Client _client;
  final Future<String?> Function() _apiKey;

  @override
  Market get market => Market.crypto;

  /// Every coin in one `simple/price` request. Coins without a CoinGecko id
  /// (entered by hand) are left out. The previous close is the price 24 h
  /// ago, derived from the 24 h change.
  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async {
    final byRef = {for (final a in assets) ?a.providerRef: a};
    if (byRef.isEmpty) return const {};
    final key = (await _apiKey())?.trim() ?? '';
    final body = await _get('simple/price', {
      'ids': byRef.keys.join(','),
      'vs_currencies': 'usd',
      'include_24hr_change': 'true',
      'include_last_updated_at': 'true',
    }, key);
    return {
      for (final e in parseFullPrices(body).entries)
        if (byRef[e.key] case final asset?) asset.id: e.value,
    };
  }

  /// Price history of one coin over the last [days], in USD. CoinGecko picks
  /// the spacing: 5 min for 1 day, hourly up to 90 days, daily beyond.
  Future<List<PricePoint>> history(String coinId, int days) async {
    final key = (await _apiKey())?.trim() ?? '';
    final body = await _get('coins/$coinId/market_chart', {
      'vs_currency': 'usd',
      'days': '$days',
    }, key);
    return parseHistory(body);
  }

  /// Logo URL of each coin, by CoinGecko id, in one `coins/markets` request.
  Future<Map<String, String>> imageUrls(List<String> coinIds) async {
    if (coinIds.isEmpty) return const {};
    final key = (await _apiKey())?.trim() ?? '';
    return parseImages(
      await _get('coins/markets', {
        'vs_currency': 'usd',
        'ids': coinIds.join(','),
      }, key),
    );
  }

  static Map<String, String> parseImages(String body) {
    final rows = jsonDecode(body);
    if (rows is! List) return const {};
    return {
      for (final r in rows)
        if (r case {'id': final String id, 'image': final String url}) id: url,
    };
  }

  @override
  Future<List<AssetQuote>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final key = (await _apiKey())?.trim() ?? '';
    final coins = parseSearch(await _get('search', {'query': q}, key));
    if (coins.isEmpty) return const [];
    final prices = parsePrices(
      await _get('simple/price', {
        'ids': coins.map((c) => c.id).join(','),
        'vs_currencies': 'usd',
      }, key),
    );
    return [
      for (final c in coins)
        if (prices[c.id] case final price?) AssetQuote(c.asset, price),
    ];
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
            Uri.https(host, '/api/v3/$path', params),
            headers: {if (key.isNotEmpty) 'x-cg-demo-api-key': key},
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const ProviderException('No se pudo conectar con CoinGecko');
    }
    switch (res.statusCode) {
      case 200:
        return res.body;
      case 401 || 403:
        throw const ProviderException('La API key de CoinGecko no es válida');
      case 429:
        throw const ProviderException(
          'CoinGecko: límite de consultas alcanzado, espera un minuto',
        );
      default:
        throw ProviderException('CoinGecko respondió ${res.statusCode}');
    }
  }

  /// Coins from a `search` response. Several coins can share a ticker; the
  /// app identifies an asset by ticker + market, so only the first one (the
  /// largest by market cap) of each ticker is kept.
  static List<({String id, Asset asset})> parseSearch(String body) {
    final json = jsonDecode(body);
    final rows = json is Map<String, dynamic> ? json['coins'] : null;
    if (rows is! List) return const [];
    final seen = <String>{};
    final out = <({String id, Asset asset})>[];
    for (final row in rows.whereType<Map<String, dynamic>>()) {
      final id = row['id'];
      final symbol = (row['symbol'] as String?)?.toUpperCase();
      if (id is! String || symbol == null || !seen.add(symbol)) continue;
      out.add((
        id: id,
        asset: Asset(
          symbol: symbol,
          name: (row['name'] as String?) ?? symbol,
          market: Market.crypto,
          kind: AssetKind.crypto,
          currency: 'USD',
          providerRef: id,
        ),
      ));
      if (out.length == maxResults) break;
    }
    return out;
  }

  /// USD price by coin id from a `simple/price` response.
  static Map<String, Decimal> parsePrices(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) return const {};
    return {
      for (final e in json.entries)
        if (e.value is Map<String, dynamic>)
          if (decimalFromJson(e.value['usd']) case final price?)
            if (price > Decimal.zero) e.key: price,
    };
  }

  static Map<String, Quote> parseFullPrices(String body) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) return const {};
    final out = <String, Quote>{};
    for (final e in json.entries) {
      final v = e.value;
      if (v is! Map<String, dynamic>) continue;
      final price = decimalFromJson(v['usd']);
      if (price == null || price <= Decimal.zero) continue;
      final change = decimalFromJson(v['usd_24h_change']);
      final updated = v['last_updated_at'];
      final factor = change == null
          ? null
          : Decimal.one +
                (change / Decimal.fromInt(100)).toDecimal(
                  scaleOnInfinitePrecision: 12,
                );
      out[e.key] = Quote(
        price: price,
        previousClose: factor == null || factor <= Decimal.zero
            ? null
            : (price / factor).toDecimal(scaleOnInfinitePrecision: 12),
        quotedAt: updated is int
            ? DateTime.fromMillisecondsSinceEpoch(updated * 1000)
            : DateTime.now(),
      );
    }
    return out;
  }

  /// `prices` of a `market_chart` response: [[ms, price], ...].
  static List<PricePoint> parseHistory(String body) {
    final json = jsonDecode(body);
    final rows = json is Map<String, dynamic> ? json['prices'] : null;
    if (rows is! List) return const [];
    return [
      for (final r in rows)
        if (r is List && r.length == 2 && r[0] is num)
          if (decimalFromJson(r[1]) case final price?)
            PricePoint(
              DateTime.fromMillisecondsSinceEpoch((r[0] as num).toInt()),
              price,
            ),
    ];
  }
}
