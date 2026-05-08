import '../../core/platform/usage_data_service.dart';
import '../../domain/models/brainrot_state.dart';
import 'usage_repository.dart';

/// Pulls today's per-app screen-time data from the platform and persists it
/// to the local Drift DB, returning the resulting [BrainrotState].
///
/// The sync is idempotent — `UsageRepository.saveDay` overwrites the row for
/// today on every call. Phase 9.3 will schedule periodic background runs via
/// WorkManager so the widget and notifications see fresh data without the user
/// opening the app.
class UsageSyncService {
  const UsageSyncService({
    required this.dataService,
    required this.repository,
  });

  final UsageDataService dataService;
  final UsageRepository repository;

  Future<BrainrotState> syncToday() async {
    final apps = await dataService.queryToday();
    final total = apps.fold<Duration>(
      Duration.zero,
      (sum, a) => sum + a.duration,
    );
    final today = DateTime.now();
    await repository.saveDay(date: today, total: total, apps: apps);
    return repository.getDay(today);
  }
}
