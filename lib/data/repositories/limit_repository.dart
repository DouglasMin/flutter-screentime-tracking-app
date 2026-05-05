import 'dart:convert';

import 'package:drift/drift.dart' hide Limit;

import '../../domain/models/limit.dart';
import '../db/database.dart';

class LimitRepository {
  LimitRepository(this._db);
  final AppDatabase _db;

  Future<int> add(Limit l) {
    return _db.into(_db.limits).insert(
          LimitsCompanion.insert(
            type: l.type.name,
            targetId: Value(l.targetId),
            dailyMaxMinutes: l.dailyMax.inMinutes,
            notifyAtPercentJson: Value(jsonEncode(l.notifyAtPercent)),
          ),
        );
  }

  Future<List<Limit>> listAll() async {
    final rows = await _db.select(_db.limits).get();
    return rows.map(_rowToLimit).toList();
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.limits)..where((t) => t.id.equals(id))).go();
  }

  Limit _rowToLimit(LimitRow r) {
    return Limit(
      type: LimitType.values.byName(r.type),
      targetId: r.targetId,
      dailyMax: Duration(minutes: r.dailyMaxMinutes),
      notifyAtPercent:
          (jsonDecode(r.notifyAtPercentJson) as List).cast<int>(),
    );
  }
}
