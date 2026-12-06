import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/market/bvl_provider.dart';
import '../../data/market/coingecko_provider.dart';
import '../../data/market/finnhub_provider.dart';
import '../../data/market/market_search.dart';
import '../../data/settings/api_key_store.dart';
import '../../domain/models/models.dart';
import '../settings/settings_providers.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Searches the real providers. Keys are read on every search, so a key
/// saved in Ajustes works right away.
final marketSearchProvider = Provider<MarketSearch>((ref) {
  final client = ref.watch(httpClientProvider);
  final keys = ref.watch(apiKeyStoreProvider);
  return MarketSearch([
    FinnhubProvider(client, () => keys.read(ApiKeyId.finnhub)),
    BvlProvider(client),
    CoinGeckoProvider(client, () => keys.read(ApiKeyId.coingecko)),
  ]);
});

typedef SearchKey = ({String query, Market? market});

final assetSearchProvider = FutureProvider.autoDispose
    .family<SearchOutcome, SearchKey>(
      (ref, key) =>
          ref.watch(marketSearchProvider).search(key.query, market: key.market),
    );
