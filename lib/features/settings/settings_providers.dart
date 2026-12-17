import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/backup_service.dart';
import '../../data/settings/api_key_store.dart';
import '../portfolio/portfolio_providers.dart';

final apiKeyStoreProvider = Provider<ApiKeyStore>((ref) => SecureApiKeyStore());

/// The saved key, for showing it in Ajustes. Invalidate after a write.
final apiKeyProvider = FutureProvider.family<String?, ApiKeyId>(
  (ref, id) => ref.watch(apiKeyStoreProvider).read(id),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);
