import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../domain/models/models.dart';
import '../asset_detail/asset_detail_screen.dart';
import '../market/market_data_providers.dart';
import '../transaction/asset_picker_screen.dart';
import 'watchlist_providers.dart';
import 'widgets/watch_tile.dart';

/// The favorites tab (R-34): assets followed without being held, with
/// their price and the day's change. The search adds to it; a swipe or the
/// star of an asset's detail removes from it.
class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(watchlistProvider);
    final items = async.value;
    final logoOf = ref.watch(logoOfProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.textPrimary,
          backgroundColor: AppColors.surfaceHigh,
          onRefresh: () async {
            await ref.read(marketRefreshProvider.notifier).refresh(force: true);
            await ref.read(watchlistProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Favoritos',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Agregar a favoritos',
                      icon: const Icon(Icons.search, size: 28),
                      color: AppColors.textPrimary,
                      onPressed: () => _add(context, ref),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: AppSpacing.screenPadding,
                child: switch ((items, async.error)) {
                  (final items?, _) when items.isEmpty => _Empty(
                    onAdd: () => _add(context, ref),
                  ),
                  (final items?, _) => _List(
                    items: items,
                    logoOf: logoOf,
                    onTap: (item) => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AssetDetailScreen(
                          asset: item.asset,
                          scope: const AllPortfolios(),
                        ),
                      ),
                    ),
                    onRemove: (item) => _remove(context, ref, item),
                  ),
                  (null, final error?) => Text(
                    'No se pudo cargar: $error',
                    style: AppTextStyles.caption,
                  ),
                  _ => const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the search; the picked asset goes straight to the favorites.
  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await Navigator.of(context).push<AssetQuote>(
      MaterialPageRoute(
        builder: (_) => const AssetPickerScreen(title: 'Agregar a favoritos'),
      ),
    );
    if (picked == null) return;
    final already = await ref.read(isWatchedProvider(picked.asset).future);
    if (!already) {
      await ref.read(watchlistActionsProvider).set(picked, on: true);
    }
    _say(
      messenger,
      already
          ? '${picked.asset.symbol} ya está en favoritos'
          : '${picked.asset.symbol} agregado a favoritos',
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    WatchItem item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final quote = AssetQuote(item.asset, item.price);
    await ref.read(watchlistActionsProvider).set(quote, on: false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceHigh,
          content: Text(
            '${item.asset.symbol} quitado de favoritos',
            style: AppTextStyles.body,
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            textColor: AppColors.accent,
            onPressed: () =>
                ref.read(watchlistActionsProvider).set(quote, on: true),
          ),
        ),
      );
  }

  static void _say(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHigh,
        content: Text(text, style: AppTextStyles.body),
      ),
    );
}

class _List extends StatefulWidget {
  const _List({
    required this.items,
    required this.logoOf,
    required this.onTap,
    required this.onRemove,
  });

  final List<WatchItem> items;
  final AssetLogo? Function(Asset) logoOf;
  final ValueChanged<WatchItem> onTap;
  final ValueChanged<WatchItem> onRemove;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  /// Rows swiped away: a dismissed row must leave the tree at once, before
  /// the reloaded list arrives.
  final _hidden = <String>{};

  @override
  void didUpdateWidget(_List old) {
    super.didUpdateWidget(old);
    if (!identical(old.items, widget.items)) _hidden.clear();
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final i in widget.items)
        if (!_hidden.contains(i.asset.id)) i,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Activos', trailing: '${items.length}'),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
          Dismissible(
            key: ValueKey(items[i].asset.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) {
              final item = items[i];
              setState(() => _hidden.add(item.asset.id));
              widget.onRemove(item);
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              color: AppColors.negative.withValues(alpha: 0.15),
              child: const Icon(Icons.star_outline, color: AppColors.negative),
            ),
            child: WatchTile(
              item: items[i],
              logo: widget.logoOf(items[i].asset),
              onTap: () => widget.onTap(items[i]),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Desliza a la izquierda para quitar un activo.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Column(
      children: [
        const Icon(Icons.star_outline, size: 36, color: AppColors.textTertiary),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Todavía no tienes favoritos.',
          style: AppTextStyles.body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          'Sigue el precio de activos que no tienes.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.surfaceHigh,
            foregroundColor: AppColors.textPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: onAdd,
          icon: const Icon(Icons.search, size: 18),
          label: const Text('Buscar activo'),
        ),
      ],
    ),
  );
}
