import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('opens at schema version 1', () {
    expect(db.schemaVersion, 1);
  });

  test('round-trips a SettingsKv row', () async {
    await db.into(db.settingsKv).insert(
          SettingsKvCompanion.insert(key: 'theme', value: 'dark'),
        );
    final row = await (db.select(db.settingsKv)
          ..where((t) => t.key.equals('theme')))
        .getSingle();
    expect(row.value, 'dark');
  });
}
