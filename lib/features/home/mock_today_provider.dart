import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/brainrot_calculator.dart';
import '../../domain/models/app_usage.dart';
import '../../domain/models/brainrot_state.dart';

final todayMockProvider = Provider<BrainrotState>((ref) {
  const total = Duration(hours: 5, minutes: 23);
  return BrainrotState(
    date: DateTime.now(),
    totalScreenTime: total,
    topApps: const [
      AppUsage(
        bundleId: 'com.tiktok',
        displayName: 'TikTok',
        duration: Duration(hours: 2, minutes: 14),
        sessionCount: 12,
      ),
      AppUsage(
        bundleId: 'com.instagram',
        displayName: 'Instagram',
        duration: Duration(hours: 1, minutes: 3),
        sessionCount: 8,
      ),
      AppUsage(
        bundleId: 'com.youtube',
        displayName: 'YouTube',
        duration: Duration(minutes: 42),
        sessionCount: 3,
      ),
    ],
    level: BrainrotCalculator.defaultScale.levelFor(total),
  );
});

final yesterdayMockProvider = Provider<BrainrotState>((ref) {
  const total = Duration(hours: 4, minutes: 36);
  return BrainrotState(
    date: DateTime.now().subtract(const Duration(days: 1)),
    totalScreenTime: total,
    topApps: const [],
    level: BrainrotCalculator.defaultScale.levelFor(total),
  );
});
