import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import '../../domain/models/models.dart';
import '../db/database.dart';
import 'coingecko_provider.dart';

/// Where an asset's logo is stored, or null if there is no source for it
/// (BVL, or a coin entered by hand).
String? logoKey(Asset asset) => switch (asset.market) {
  Market.us => 'us:${asset.symbol.toUpperCase()}',
  Market.crypto =>
    asset.providerRef == null ? null : 'crypto:${asset.providerRef}',
  Market.bvl => null,
};

/// Downloads each asset's logo once and keeps it in the database, so it
/// shows offline. US stocks and ETFs come from Financial Modeling Prep (no
/// key; an ETF gets its issuer's logo), crypto from CoinGecko. An asset
/// without a logo is retried after [retryAfter]. Everything fails soft: the
/// app shows the initials instead.
class LogoService {
  LogoService({
    required AppDatabase db,
    required http.Client client,
    required CoinGeckoProvider coinGecko,
    DateTime Function()? now,
  }) : _db = db,
       _client = client,
       _coinGecko = coinGecko,
       _now = now ?? DateTime.now;

  static const retryAfter = Duration(days: 30);

  /// After a network error or a refused request (CoinGecko's rate limit
  /// without a key), how long to wait before asking again.
  static const backoff = Duration(minutes: 5);
  static const maxBytes = 512 * 1024;
  static const fmpHost = 'financialmodelingprep.com';

  final AppDatabase _db;
  final http.Client _client;
  final CoinGeckoProvider _coinGecko;
  final DateTime Function() _now;
  DateTime? _pausedUntil;

  /// Every logo found, by [logoKey].
  Future<Map<String, AssetLogo>> all() async => {
    for (final r in await (_db.select(
      _db.assetLogos,
    )..where((t) => t.bytes.isNotNull())).get())
      r.key: AssetLogo(r.bytes!, onDark: r.onDark),
  };

  /// Whether a logo is light on a transparent background, so it would
  /// vanish on the white disc: a fair share of see-through pixels, and the
  /// visible ones bright on average. A file that cannot be decoded is false.
  static bool needsDarkDisc(Uint8List bytes) {
    final image = img.decodeImage(bytes);
    if (image == null) return false;
    var total = 0, clear = 0, visible = 0;
    var luminance = 0.0;
    final step = (image.width * image.height / 4000).ceil().clamp(1, 64);
    var i = 0;
    for (final p in image) {
      if (i++ % step != 0) continue;
      total++;
      final a = p.aNormalized;
      if (a < 0.12) {
        clear++;
        continue;
      }
      visible++;
      luminance +=
          0.2126 * p.rNormalized +
          0.7152 * p.gNormalized +
          0.0722 * p.bNormalized;
    }
    if (total == 0 || visible == 0) return false;
    return clear / total > 0.1 && luminance / visible > 0.8;
  }

  /// Fetches the logos still missing for [assets]. Returns whether any new
  /// one was saved. Cheap when nothing is missing (no request), so it can
  /// run on every refresh; after a failure it waits [backoff].
  Future<bool> sync(Iterable<Asset> assets) async {
    final paused = _pausedUntil;
    if (paused != null && _now().isBefore(paused)) return false;
    _pausedUntil = null;
    final known = {
      for (final r in await _db.select(_db.assetLogos).get()) r.key: r,
    };
    final cutoff = _now().subtract(retryAfter);
    bool due(String key) {
      final row = known[key];
      return row == null ||
          (row.bytes == null && row.fetchedAt.isBefore(cutoff));
    }

    final us = <String>{};
    final coins = <String>{};
    for (final a in assets) {
      final key = logoKey(a);
      if (key == null || !due(key)) continue;
      if (a.market == Market.crypto) {
        coins.add(a.providerRef!);
      } else {
        us.add(a.symbol.toUpperCase());
      }
    }

    var saved = false;
    for (final symbol in us) {
      final uri = Uri.https(fmpHost, '/image-stock/$symbol.png');
      saved |= await _fetch('us:$symbol', uri);
    }
    if (coins.isNotEmpty) {
      final Map<String, String> urls;
      try {
        urls = await _coinGecko.imageUrls(coins.toList());
      } catch (_) {
        _pausedUntil = _now().add(backoff);
        return saved;
      }
      for (final id in coins) {
        final url = Uri.tryParse(urls[id] ?? '');
        if (url == null || !url.hasScheme) {
          await _save('crypto:$id', null);
        } else {
          saved |= await _fetch('crypto:$id', url);
        }
      }
    }
    return saved;
  }

  /// Downloads one image. A 404 records "no logo"; a network or server
  /// error records nothing, so the next sync tries again.
  Future<bool> _fetch(String key, Uri uri) async {
    final http.Response res;
    try {
      res = await _client.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      _pausedUntil = _now().add(backoff);
      return false;
    }
    final type = res.headers['content-type'] ?? '';
    final ok =
        res.statusCode == 200 &&
        type.startsWith('image/') &&
        res.bodyBytes.isNotEmpty &&
        res.bodyBytes.length <= maxBytes;
    if (ok) {
      await _save(key, res.bodyBytes, onDark: needsDarkDisc(res.bodyBytes));
      return true;
    }
    if (res.statusCode == 404 || res.statusCode == 200) {
      await _save(key, null);
    } else {
      _pausedUntil = _now().add(backoff);
    }
    return false;
  }

  Future<void> _save(String key, Uint8List? bytes, {bool onDark = false}) => _db
      .into(_db.assetLogos)
      .insertOnConflictUpdate(
        AssetLogosCompanion.insert(
          key: key,
          bytes: Value(bytes),
          onDark: Value(onDark),
          fetchedAt: _now(),
        ),
      );
}
