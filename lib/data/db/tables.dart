import 'package:drift/drift.dart';

@DataClassName('DailyUsageRow')
class DailyUsage extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().unique()();
  IntColumn get totalMinutes => integer()();
}

@DataClassName('AppUsageRow')
class AppUsageRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  TextColumn get bundleId => text()();
  TextColumn get displayName => text()();
  IntColumn get minutes => integer()();
  IntColumn get sessionCount => integer().withDefault(const Constant(0))();
}

@DataClassName('LimitRow')
class Limits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // 'app' | 'category' | 'total'
  TextColumn get targetId => text().nullable()();
  IntColumn get dailyMaxMinutes => integer()();
  TextColumn get notifyAtPercentJson =>
      text().withDefault(const Constant('[80,100]'))();
}

@DataClassName('SettingsKvRow')
class SettingsKv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column<Object>> get primaryKey => {key};
}
