import 'package:drift/drift.dart';

import '../../domain/brainrot_calculator.dart';
import '../../domain/models/app_usage.dart';
import '../../domain/models/brainrot_state.dart';
import '../db/database.dart';

class UsageRepository {
  UsageRepository(this._db);
  final AppDatabase _db;

  Future<void> saveDay({
    required DateTime date,
    required Duration total,
    required List<AppUsage> apps,
  }) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    await _db.transaction(() async {
      await (_db.delete(_db.dailyUsage)
            ..where((t) => t.date.equals(dateOnly)))
          .go();
      await (_db.delete(_db.appUsageRows)
            ..where((t) => t.date.equals(dateOnly)))
          .go();
      await _db.into(_db.dailyUsage).insert(
            DailyUsageCompanion.insert(
              date: dateOnly,
              totalMinutes: total.inMinutes,
            ),
          );
      for (final a in apps) {
        await _db.into(_db.appUsageRows).insert(
              AppUsageRowsCompanion.insert(
                date: dateOnly,
                bundleId: a.bundleId,
                displayName: a.displayName,
                minutes: a.duration.inMinutes,
                sessionCount: Value(a.sessionCount),
              ),
            );
      }
    });
  }

  Future<BrainrotState> getDay(DateTime date) async {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final dayRow = await (_db.select(_db.dailyUsage)
          ..where((t) => t.date.equals(dateOnly)))
        .getSingleOrNull();
    final apps = await (_db.select(_db.appUsageRows)
          ..where((t) => t.date.equals(dateOnly)))
        .get();
    final total = Duration(minutes: dayRow?.totalMinutes ?? 0);
    return BrainrotState(
      date: dateOnly,
      totalScreenTime: total,
      topApps: apps
          .map(
            (r) => AppUsage(
              bundleId: r.bundleId,
              displayName: r.displayName,
              duration: Duration(minutes: r.minutes),
              sessionCount: r.sessionCount,
            ),
          )
          .toList(),
      level: BrainrotCalculator.defaultScale.levelFor(total),
    );
  }

  Future<List<BrainrotState>> getRange({
    required DateTime from,
    required DateTime to,
  }) async {
    final results = <BrainrotState>[];
    var d = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    while (!d.isAfter(end)) {
      results.add(await getDay(d));
      d = d.add(const Duration(days: 1));
    }
    return results;
  }
}
