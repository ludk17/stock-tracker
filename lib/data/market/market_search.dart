import '../../domain/models/models.dart';
import 'quote_provider.dart';

/// What a search across markets returned: the hits, plus the markets that
/// could not answer and why. One failing market never hides the others.
class SearchOutcome {
  const SearchOutcome(this.results, this.errors);
  final List<AssetQuote> results;
  final Map<Market, String> errors;

  static const empty = SearchOutcome([], {});
}

/// Asks every provider in parallel and merges the answers.
class MarketSearch {
  MarketSearch(this.providers);
  final List<QuoteProvider> providers;

  /// Searches [query] in [market], or in every market when it is null.
  Future<SearchOutcome> search(String query, {Market? market}) async {
    final q = query.trim();
    if (q.isEmpty) return SearchOutcome.empty;
    final asked = [
      for (final p in providers)
        if (market == null || p.market == market) p,
    ];
    final errors = <Market, String>{};
    final answers = await Future.wait(
      asked.map((p) async {
        try {
          return await p.search(q);
        } on ProviderException catch (e) {
          errors[p.market] = e.message;
        } catch (_) {
          errors[p.market] = 'No se pudo completar la búsqueda';
        }
        return const <AssetQuote>[];
      }),
    );
    return SearchOutcome(rank(q, [for (final a in answers) ...a]), errors);
  }

  /// Best matches first: exact ticker, ticker prefix, name prefix, then the
  /// rest. Ties keep each provider's own order (relevance, market cap).
  static List<AssetQuote> rank(String query, List<AssetQuote> hits) {
    final q = foldForSearch(query.trim());
    int score(AssetQuote h) {
      final symbol = foldForSearch(h.asset.symbol);
      final name = foldForSearch(h.asset.name);
      if (symbol == q) return 0;
      if (symbol.startsWith(q)) return 1;
      if (name.startsWith(q)) return 2;
      if (name.split(RegExp(r'\s+')).any((w) => w.startsWith(q))) return 3;
      return 4;
    }

    final indexed = [for (var i = 0; i < hits.length; i++) (i, hits[i])];
    indexed.sort((a, b) {
      final byScore = score(a.$2).compareTo(score(b.$2));
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }
}
