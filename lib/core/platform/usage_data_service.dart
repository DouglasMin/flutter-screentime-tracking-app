import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_usage.dart';

/// Reads today's per-app screen-time data from the platform.
///
/// - **Android (Phase 9, real impl):** wraps `UsageStatsManager.queryAndAggregateUsageStats`
///   from local midnight to now. Requires `PACKAGE_USAGE_STATS` to be granted
///   (Phase 8 wires the permission flow); without it, the system returns no
///   entries and this service returns an empty list.
/// - **iOS (Phase 12, pending):** will read `daily_report.json` from the App
///   Group container written by the `DeviceActivityReportExtension`. Until
///   then iOS falls back to the Stub which returns an empty list.
abstract class UsageDataService {
  /// Per-app foreground time today (since local midnight), sorted desc by
  /// duration. Apps with zero foreground time are excluded.
  Future<List<AppUsage>> queryToday();
}

class StubUsageDataService implements UsageDataService {
  const StubUsageDataService();

  @override
  Future<List<AppUsage>> queryToday() async => const [];
}

class AndroidUsageDataService implements UsageDataService {
  const AndroidUsageDataService();

  static const _channel = MethodChannel('brainrot/usage_stats');

  @override
  Future<List<AppUsage>> queryToday() async {
    try {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'queryToday',
      );
      if (raw == null) return const [];
      return raw.map(_toAppUsage).toList(growable: false);
    } on PlatformException catch (e, st) {
      developer.log(
        'Android queryToday failed',
        name: 'UsageDataService',
        error: e,
        stackTrace: st,
      );
      return const [];
    } on MissingPluginException {
      // No native handler registered (tests / non-Android). Empty result is
      // the safe fallback — caller will render mock or empty state.
      return const [];
    }
  }

  AppUsage _toAppUsage(Map<Object?, Object?> entry) {
    final bundleId = entry['bundleId'] as String? ?? '';
    final name = entry['name'] as String? ?? bundleId;
    final minutes = (entry['minutes'] as int?) ?? 0;
    return AppUsage(
      bundleId: bundleId,
      displayName: name,
      duration: Duration(minutes: minutes),
      sessionCount: 0, // queryAndAggregateUsageStats does not expose session count
    );
  }
}

final usageDataServiceProvider = Provider<UsageDataService>((ref) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const AndroidUsageDataService();
  }
  return const StubUsageDataService();
});
