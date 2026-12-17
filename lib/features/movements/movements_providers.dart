import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/ledger.dart';
import '../../domain/models/models.dart';
import '../portfolio/portfolio_providers.dart';

/// Every movement of a scope, newest first (R-24).
final movementHistoryProvider = FutureProvider.autoDispose
    .family<MovementHistory, PortfolioScope>(
      (ref, scope) => ref.watch(portfolioRepositoryProvider).history(scope),
    );
