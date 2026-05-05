import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/usage_repository.dart';
import 'package:brainrot/domain/models/app_usage.dart';

void main() {
  late AppDatabase db;
  late UsageRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = UsageRepository(db);
  });
  tearDown(() => db.close());

  test('saveDay stores total + apps and is idempotent on date', () async {
    final date = DateTime(2026, 5, 4);
    await repo.saveDay(
      date: date,
      total: const Duration(hours: 5, minutes: 23),
      apps: const [
        AppUsage(
          bundleId: 'com.tiktok',
          displayName: 'TikTok',
          duration: Duration(hours: 2, minutes: 14),
          sessionCount: 12,
        ),
      ],
    );
    // overwrite same date
    await repo.saveDay(
      date: date,
      total: const Duration(hours: 6),
      apps: const [],
    );
    final state = await repo.getDay(date);
    expect(state.totalScreenTime, const Duration(hours: 6));
    expect(state.topApps, isEmpty);
  });

  test('getRange returns days inclusive of both ends', () async {
    for (var i = 0; i < 7; i++) {
      await repo.saveDay(
        date: DateTime(2026, 5, 1).add(Duration(days: i)),
        total: Duration(hours: i),
        apps: const [],
      );
    }
    final week = await repo.getRange(
      from: DateTime(2026, 5, 1),
      to: DateTime(2026, 5, 7),
    );
    expect(week.length, 7);
    expect(week.first.totalScreenTime, Duration.zero);
    expect(week.last.totalScreenTime, const Duration(hours: 6));
  });

  test('getDay for a date with no row returns zero state', () async {
    final state = await repo.getDay(DateTime(2026, 1, 1));
    expect(state.totalScreenTime, Duration.zero);
    expect(state.topApps, isEmpty);
  });
}
