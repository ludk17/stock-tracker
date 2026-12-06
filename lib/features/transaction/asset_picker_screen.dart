import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/formatters.dart';
import '../../core/format/labels.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/asset_avatar.dart';
import '../../core/widgets/segmented_chips.dart';
import '../../data/market/market_search.dart';
import '../../domain/models/models.dart';
import '../portfolio/portfolio_providers.dart';
import '../search/search_providers.dart';
import '../market/market_data_providers.dart';

/// Search the real market providers and pick an asset. Pops with the chosen
/// [AssetQuote], already registered in the repository.
class AssetPickerScreen extends ConsumerStatefulWidget {
  const AssetPickerScreen({super.key, this.title = 'Elegir activo'});

  final String title;

  /// Wait after the last keystroke before searching, to stay within the
  /// providers' free tiers.
  static const debounce = Duration(milliseconds: 400);

  @override
  ConsumerState<AssetPickerScreen> createState() => _AssetPickerScreenState();
}

/// Market filter chips; null means every market.
const _markets = <Market?>[null, Market.us, Market.bvl, Market.crypto];

class _AssetPickerScreenState extends ConsumerState<AssetPickerScreen> {
  String _query = '';
  Market? _market;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AssetPickerScreen.debounce, () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  Future<void> _pick(AssetQuote quote) async {
    await ref.read(portfolioRepositoryProvider).registerAsset(quote);
    if (mounted) Navigator.of(context).pop(quote);
  }

  @override
  Widget build(BuildContext context) {
    final key = (query: _query, market: _market);
    final search = _query.isEmpty ? null : ref.watch(assetSearchProvider(key));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(widget.title, style: AppTextStyles.bodyStrong),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: TextField(
              autofocus: true,
              onChanged: _onChanged,
              style: AppTextStyles.body,
              cursorColor: AppColors.accent,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'Ticker o nombre',
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textTertiary,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textTertiary,
                ),
                filled: true,
                fillColor: AppColors.surface,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SegmentedChips<Market?>(
              items: _markets,
              selected: _market,
              labelOf: (m) => m == null ? 'Todos' : marketLabel(m),
              onChanged: (m) => setState(() => _market = m),
              size: ChipsSize.compact,
            ),
          ),
          Expanded(
            child: switch (search) {
              null => const _Message(
                'Busca acciones y ETF de EE. UU., '
                'valores de la BVL o criptos.',
              ),
              AsyncValue(:final value?) => _Results(
                logoOf: ref.watch(logoOfProvider),
                outcome: value,
                loading: search.isLoading,
                onPick: _pick,
              ),
              AsyncValue(:final error?) => _Message('Error: $error'),
              _ => const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.outcome,
    required this.loading,
    required this.onPick,
    required this.logoOf,
  });

  final AssetLogo? Function(Asset) logoOf;
  final SearchOutcome outcome;
  final bool loading;
  final ValueChanged<AssetQuote> onPick;

  @override
  Widget build(BuildContext context) {
    final results = outcome.results;
    final errors = outcome.errors.entries.toList();
    return Column(
      children: [
        if (loading) const LinearProgressIndicator(color: AppColors.accent),
        for (final e in errors) _Warning(e.value),
        if (results.isEmpty)
          const Expanded(child: _Message('Sin resultados'))
        else
          Expanded(
            child: ListView.separated(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: AppSpacing.screenPadding,
              itemCount: results.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.divider,
              ),
              itemBuilder: (context, i) => _ResultTile(
                quote: results[i],
                logo: logoOf(results[i].asset),
                onTap: onPick,
              ),
            ),
          ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.quote, required this.onTap, this.logo});

  final AssetQuote quote;
  final AssetLogo? logo;
  final ValueChanged<AssetQuote> onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onTap(quote),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          AssetAvatar(asset: quote.asset, logo: logo, size: 36),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quote.asset.symbol, style: AppTextStyles.bodyStrong),
                Text(
                  '${quote.asset.name} · ${marketLabel(quote.asset.market)}',
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatPrice(
              quote.price,
              quote.asset.currency,
              crypto: quote.asset.market == Market.crypto,
            ),
            style: AppTextStyles.body,
          ),
        ],
      ),
    ),
  );
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xs,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Row(
      children: [
        const Icon(Icons.info_outline, size: 16, color: AppColors.textTertiary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: AppTextStyles.caption)),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Align(
      alignment: Alignment.topCenter,
      child: Text(
        text,
        style: AppTextStyles.caption,
        textAlign: TextAlign.center,
      ),
    ),
  );
}
