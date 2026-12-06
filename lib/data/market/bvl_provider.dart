import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/models.dart';
import 'quote_provider.dart';

/// BVL (Lima). One POST to the unofficial endpoint the BVL website uses
/// returns the whole market (~800 securities), which is then filtered on the
/// device. The listing is cached for [cacheFor]; if a later request fails the
/// last listing is used instead (fail soft).
class BvlProvider implements QuoteProvider {
  BvlProvider(this._client, {DateTime Function()? now, this.cacheFor = _ttl})
    : _now = now ?? DateTime.now;

  static const _ttl = Duration(seconds: 60);
  static final endpoint = Uri.parse(
    'https://dataondemand.bvl.com.pe/v1/stock-quote/market',
  );
  static const maxResults = 25;

  final http.Client _client;
  final DateTime Function() _now;
  final Duration cacheFor;

  List<BvlListing>? _listing;
  DateTime? _fetchedAt;

  @override
  Market get market => Market.bvl;

  @override
  Future<Map<String, Quote>> quotes(List<Asset> assets) async {
    if (assets.isEmpty) return const {};
    final bySymbol = {for (final l in await _market()) l.asset.symbol: l};
    return {
      for (final a in assets)
        if (bySymbol[a.symbol] case final l?) a.id: l.quote,
    };
  }

  @override
  Future<List<AssetQuote>> search(String query) async {
    final q = foldForSearch(query.trim());
    if (q.isEmpty) return const [];
    final listing = await _market();
    return listing
        .where(
          (e) =>
              foldForSearch(e.asset.symbol).contains(q) ||
              foldForSearch(e.asset.name).contains(q),
        )
        .take(maxResults)
        .toList();
  }

  Future<List<BvlListing>> _market() async {
    final cached = _listing;
    final fetchedAt = _fetchedAt;
    if (cached != null &&
        fetchedAt != null &&
        _now().difference(fetchedAt) < cacheFor) {
      return cached;
    }
    try {
      final res = await _client
          .post(
            endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'sector': '',
              'isToday': true,
              'companyCode': '',
              'inputCompany': '',
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw ProviderException('BVL respondió ${res.statusCode}');
      }
      final listing = parseMarket(utf8.decode(res.bodyBytes));
      _listing = listing;
      _fetchedAt = _now();
      return listing;
    } catch (e) {
      if (cached != null) return cached;
      throw e is ProviderException
          ? e
          : const ProviderException('No se pudo consultar la BVL');
    }
  }

  /// Securities in the BVL response. The price is the last trade of the day,
  /// or the previous close when nothing traded today. Rows without either are
  /// left out.
  static List<BvlListing> parseMarket(String body) {
    final json = jsonDecode(body);
    final rows = json is Map<String, dynamic> ? json['content'] : null;
    if (rows is! List) {
      throw const ProviderException('La BVL cambió el formato de su respuesta');
    }
    final out = <BvlListing>[];
    for (final row in rows.whereType<Map<String, dynamic>>()) {
      final symbol = (row['nemonico'] as String?)?.trim() ?? '';
      // A 0 means "no price", not a price of 0.
      final last = _positive(decimalFromJson(row['last']));
      final previous = _positive(decimalFromJson(row['previous']));
      final price = last ?? previous;
      if (symbol.isEmpty || price == null) continue;
      final name =
          ((row['companyName'] ?? row['shortName']) as String?)?.trim() ??
          symbol;
      final quotedAt = last != null
          ? _utcTime(row['lastDate'])
          : _limaClose(row['previousDate']);
      out.add(
        BvlListing(
          Asset(
            symbol: symbol,
            name: name,
            market: Market.bvl,
            kind: RegExp(r'\bETF\b', caseSensitive: false).hasMatch(name)
                ? AssetKind.etf
                : AssetKind.stock,
            currency: row['currency'] == 'S/' ? 'PEN' : 'USD',
          ),
          Quote(
            price: price,
            previousClose: last != null ? previous : null,
            quotedAt: quotedAt ?? DateTime.now(),
          ),
        ),
      );
    }
    return out;
  }

  /// "2026-12-04T20:59:46" is UTC, though it has no zone: the BVL closes
  /// at 16:00 Lima, and its last trades come stamped around 20:59.
  static DateTime? _utcTime(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse('${value}Z')?.toLocal();
  }

  /// The 16:00 close of a "2026-12-03" date, in Lima time.
  static DateTime? _limaClose(Object? value) {
    if (value is! String) return null;
    final d = DateTime.tryParse('${value}T16:00:00Z');
    return d?.add(const Duration(hours: 5)).toLocal();
  }
}

/// A security of the BVL listing with its full quote.
class BvlListing extends AssetQuote {
  BvlListing(Asset asset, this.quote) : super(asset, quote.price);
  final Quote quote;
}

Decimal? _positive(Decimal? v) => v == null || v <= Decimal.zero ? null : v;
