import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../market/market_data_providers.dart';
import '../portfolio/portfolio_overview_screen.dart';
import '../settings/settings_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  /// How often prices refresh while the app is in the foreground (R-60).
  static const refreshEvery = Duration(seconds: 60);

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _index = 0;
  Timer? _timer;

  bool get _sync => ref.read(marketSyncEnabledProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_sync) WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final market = ref.read(marketRefreshProvider.notifier);
    await market.fxIfDue();
    await ref.read(priceServiceProvider).compact();
    // The refresh also fetches the missing logos, once the prices are in.
    await market.refresh();
    _schedule();
    unawaited(ref.read(historySyncProvider.notifier).run());
  }

  /// Polls while in the foreground; [MarketHours] decides which markets.
  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(AppShell.refreshEvery, (_) async {
      final on = ref.read(autoRefreshProvider).value ?? true;
      if (on) await ref.read(marketRefreshProvider.notifier).refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_sync) return;
    switch (state) {
      case AppLifecycleState.resumed:
        final market = ref.read(marketRefreshProvider.notifier);
        // A new day may have started while in the background.
        market.fxIfDue().then((_) => market.refresh());
        _schedule();
        unawaited(ref.read(historySyncProvider.notifier).run());
      case AppLifecycleState.paused || AppLifecycleState.hidden:
        _timer?.cancel();
        _timer = null;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          PortfolioOverviewScreen(),
          _Placeholder(title: 'Buscar', icon: Icons.search),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Portafolio',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Buscar'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Ajustes'),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: AppColors.textTertiary),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.xs),
          const Text('Próximamente', style: AppTextStyles.caption),
        ],
      ),
    ),
  );
}
