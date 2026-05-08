import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/screen_time_permission_service.dart';
import '../../domain/models/brainrot_state.dart';
import '../../shared/providers/providers.dart';
import 'mock_today_provider.dart';

/// Today's [BrainrotState] for the Home tab.
///
/// On Android with `PACKAGE_USAGE_STATS` granted, this triggers a sync that
/// queries `UsageStatsManager` and writes the result to the local DB before
/// returning the canonical row. On any other path (Android permission denied,
/// iOS pending Phase 11/12, test environment) this falls back to the mock
/// state so the UI always renders.
final liveTodayProvider = FutureProvider<BrainrotState>((ref) async {
  final permission = ref.watch(screenTimePermissionServiceProvider);
  final granted = await permission.hasPermission();
  if (!granted) {
    return ref.watch(todayMockProvider);
  }
  return ref.watch(usageSyncServiceProvider).syncToday();
});
