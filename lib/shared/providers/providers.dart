import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/usage_data_service.dart';
import '../../data/db/database.dart';
import '../../data/repositories/limit_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/usage_repository.dart';
import '../../data/repositories/usage_sync_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => UsageRepository(ref.watch(databaseProvider)),
);

final limitRepositoryProvider = Provider<LimitRepository>(
  (ref) => LimitRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final usageSyncServiceProvider = Provider<UsageSyncService>(
  (ref) => UsageSyncService(
    dataService: ref.watch(usageDataServiceProvider),
    repository: ref.watch(usageRepositoryProvider),
  ),
);
