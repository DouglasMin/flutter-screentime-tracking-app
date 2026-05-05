import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/limit_repository.dart';
import 'package:brainrot/domain/models/limit.dart';

void main() {
  late AppDatabase db;
  late LimitRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LimitRepository(db);
  });
  tearDown(() => db.close());

  test('add + list + delete a limit', () async {
    const newLimit = Limit(
      type: LimitType.app,
      targetId: 'com.tiktok',
      dailyMax: Duration(minutes: 90),
      notifyAtPercent: [80, 100],
    );
    final id = await repo.add(newLimit);
    expect(id, isNonZero);

    final all = await repo.listAll();
    expect(all.length, 1);
    expect(all.first.targetId, 'com.tiktok');
    expect(all.first.notifyAtPercent, [80, 100]);

    await repo.delete(id);
    expect(await repo.listAll(), isEmpty);
  });

  test('persists notify percents through JSON', () async {
    await repo.add(
      const Limit(
        type: LimitType.total,
        targetId: null,
        dailyMax: Duration(hours: 4),
        notifyAtPercent: [50, 80, 100],
      ),
    );
    final all = await repo.listAll();
    expect(all.first.notifyAtPercent, [50, 80, 100]);
    expect(all.first.type, LimitType.total);
    expect(all.first.targetId, isNull);
  });
}
