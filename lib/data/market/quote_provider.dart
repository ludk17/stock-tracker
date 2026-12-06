import 'package:decimal/decimal.dart';

import '../../domain/models/models.dart';

/// One adapter per market or provider (R-65).
abstract interface class QuoteProvider {
  Market get market;

  /// Assets whose ticker or name matches [query], with their current price.
  /// Throws [ProviderException] when the provider cannot answer.
  Future<List<AssetQuote>> search(String query);

  /// Current prices of [assets] (all of this provider's market), keyed by
  /// [Asset.id], in as few requests as the provider allows (R-64). Assets
  /// the provider has no price for are left out.
  Future<Map<String, Quote>> quotes(List<Asset> assets);
}

/// A provider failure explained in words the user can act on.
class ProviderException implements Exception {
  const ProviderException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Exact decimal from a JSON number or string, never through `double`
/// arithmetic. Returns null for missing, empty or non-numeric values.
Decimal? decimalFromJson(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return Decimal.tryParse(text);
}

/// Lowercase without accents, so that "compania" finds "COMPAÑÍA".
String foldForSearch(String s) {
  const from = 'áàäâéèëêíìïîóòöôúùüûñç';
  const to = 'aaaaeeeeiiiioooouuuunc';
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}
