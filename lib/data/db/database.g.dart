// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DailyUsageTable extends DailyUsage
    with TableInfo<$DailyUsageTable, DailyUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyUsageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _totalMinutesMeta = const VerificationMeta(
    'totalMinutes',
  );
  @override
  late final GeneratedColumn<int> totalMinutes = GeneratedColumn<int>(
    'total_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, totalMinutes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_usage';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyUsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('total_minutes')) {
      context.handle(
        _totalMinutesMeta,
        totalMinutes.isAcceptableOrUnknown(
          data['total_minutes']!,
          _totalMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyUsageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      totalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_minutes'],
      )!,
    );
  }

  @override
  $DailyUsageTable createAlias(String alias) {
    return $DailyUsageTable(attachedDatabase, alias);
  }
}

class DailyUsageRow extends DataClass implements Insertable<DailyUsageRow> {
  final int id;
  final DateTime date;
  final int totalMinutes;
  const DailyUsageRow({
    required this.id,
    required this.date,
    required this.totalMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['total_minutes'] = Variable<int>(totalMinutes);
    return map;
  }

  DailyUsageCompanion toCompanion(bool nullToAbsent) {
    return DailyUsageCompanion(
      id: Value(id),
      date: Value(date),
      totalMinutes: Value(totalMinutes),
    );
  }

  factory DailyUsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyUsageRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      totalMinutes: serializer.fromJson<int>(json['totalMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'totalMinutes': serializer.toJson<int>(totalMinutes),
    };
  }

  DailyUsageRow copyWith({int? id, DateTime? date, int? totalMinutes}) =>
      DailyUsageRow(
        id: id ?? this.id,
        date: date ?? this.date,
        totalMinutes: totalMinutes ?? this.totalMinutes,
      );
  DailyUsageRow copyWithCompanion(DailyUsageCompanion data) {
    return DailyUsageRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      totalMinutes: data.totalMinutes.present
          ? data.totalMinutes.value
          : this.totalMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyUsageRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalMinutes: $totalMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, totalMinutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyUsageRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.totalMinutes == this.totalMinutes);
}

class DailyUsageCompanion extends UpdateCompanion<DailyUsageRow> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> totalMinutes;
  const DailyUsageCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.totalMinutes = const Value.absent(),
  });
  DailyUsageCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int totalMinutes,
  }) : date = Value(date),
       totalMinutes = Value(totalMinutes);
  static Insertable<DailyUsageRow> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? totalMinutes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (totalMinutes != null) 'total_minutes': totalMinutes,
    });
  }

  DailyUsageCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<int>? totalMinutes,
  }) {
    return DailyUsageCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      totalMinutes: totalMinutes ?? this.totalMinutes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (totalMinutes.present) {
      map['total_minutes'] = Variable<int>(totalMinutes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyUsageCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalMinutes: $totalMinutes')
          ..write(')'))
        .toString();
  }
}

class $AppUsageRowsTable extends AppUsageRows
    with TableInfo<$AppUsageRowsTable, AppUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppUsageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bundleIdMeta = const VerificationMeta(
    'bundleId',
  );
  @override
  late final GeneratedColumn<String> bundleId = GeneratedColumn<String>(
    'bundle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionCountMeta = const VerificationMeta(
    'sessionCount',
  );
  @override
  late final GeneratedColumn<int> sessionCount = GeneratedColumn<int>(
    'session_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    bundleId,
    displayName,
    minutes,
    sessionCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_usage_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppUsageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('bundle_id')) {
      context.handle(
        _bundleIdMeta,
        bundleId.isAcceptableOrUnknown(data['bundle_id']!, _bundleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bundleIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('session_count')) {
      context.handle(
        _sessionCountMeta,
        sessionCount.isAcceptableOrUnknown(
          data['session_count']!,
          _sessionCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppUsageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      bundleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bundle_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      sessionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_count'],
      )!,
    );
  }

  @override
  $AppUsageRowsTable createAlias(String alias) {
    return $AppUsageRowsTable(attachedDatabase, alias);
  }
}

class AppUsageRow extends DataClass implements Insertable<AppUsageRow> {
  final int id;
  final DateTime date;
  final String bundleId;
  final String displayName;
  final int minutes;
  final int sessionCount;
  const AppUsageRow({
    required this.id,
    required this.date,
    required this.bundleId,
    required this.displayName,
    required this.minutes,
    required this.sessionCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['bundle_id'] = Variable<String>(bundleId);
    map['display_name'] = Variable<String>(displayName);
    map['minutes'] = Variable<int>(minutes);
    map['session_count'] = Variable<int>(sessionCount);
    return map;
  }

  AppUsageRowsCompanion toCompanion(bool nullToAbsent) {
    return AppUsageRowsCompanion(
      id: Value(id),
      date: Value(date),
      bundleId: Value(bundleId),
      displayName: Value(displayName),
      minutes: Value(minutes),
      sessionCount: Value(sessionCount),
    );
  }

  factory AppUsageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppUsageRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      bundleId: serializer.fromJson<String>(json['bundleId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      minutes: serializer.fromJson<int>(json['minutes']),
      sessionCount: serializer.fromJson<int>(json['sessionCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'bundleId': serializer.toJson<String>(bundleId),
      'displayName': serializer.toJson<String>(displayName),
      'minutes': serializer.toJson<int>(minutes),
      'sessionCount': serializer.toJson<int>(sessionCount),
    };
  }

  AppUsageRow copyWith({
    int? id,
    DateTime? date,
    String? bundleId,
    String? displayName,
    int? minutes,
    int? sessionCount,
  }) => AppUsageRow(
    id: id ?? this.id,
    date: date ?? this.date,
    bundleId: bundleId ?? this.bundleId,
    displayName: displayName ?? this.displayName,
    minutes: minutes ?? this.minutes,
    sessionCount: sessionCount ?? this.sessionCount,
  );
  AppUsageRow copyWithCompanion(AppUsageRowsCompanion data) {
    return AppUsageRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      bundleId: data.bundleId.present ? data.bundleId.value : this.bundleId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      sessionCount: data.sessionCount.present
          ? data.sessionCount.value
          : this.sessionCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppUsageRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bundleId: $bundleId, ')
          ..write('displayName: $displayName, ')
          ..write('minutes: $minutes, ')
          ..write('sessionCount: $sessionCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, bundleId, displayName, minutes, sessionCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppUsageRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.bundleId == this.bundleId &&
          other.displayName == this.displayName &&
          other.minutes == this.minutes &&
          other.sessionCount == this.sessionCount);
}

class AppUsageRowsCompanion extends UpdateCompanion<AppUsageRow> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<String> bundleId;
  final Value<String> displayName;
  final Value<int> minutes;
  final Value<int> sessionCount;
  const AppUsageRowsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.bundleId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.minutes = const Value.absent(),
    this.sessionCount = const Value.absent(),
  });
  AppUsageRowsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required String bundleId,
    required String displayName,
    required int minutes,
    this.sessionCount = const Value.absent(),
  }) : date = Value(date),
       bundleId = Value(bundleId),
       displayName = Value(displayName),
       minutes = Value(minutes);
  static Insertable<AppUsageRow> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<String>? bundleId,
    Expression<String>? displayName,
    Expression<int>? minutes,
    Expression<int>? sessionCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (bundleId != null) 'bundle_id': bundleId,
      if (displayName != null) 'display_name': displayName,
      if (minutes != null) 'minutes': minutes,
      if (sessionCount != null) 'session_count': sessionCount,
    });
  }

  AppUsageRowsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<String>? bundleId,
    Value<String>? displayName,
    Value<int>? minutes,
    Value<int>? sessionCount,
  }) {
    return AppUsageRowsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      bundleId: bundleId ?? this.bundleId,
      displayName: displayName ?? this.displayName,
      minutes: minutes ?? this.minutes,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (bundleId.present) {
      map['bundle_id'] = Variable<String>(bundleId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (sessionCount.present) {
      map['session_count'] = Variable<int>(sessionCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppUsageRowsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bundleId: $bundleId, ')
          ..write('displayName: $displayName, ')
          ..write('minutes: $minutes, ')
          ..write('sessionCount: $sessionCount')
          ..write(')'))
        .toString();
  }
}

class $LimitsTable extends Limits with TableInfo<$LimitsTable, LimitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LimitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyMaxMinutesMeta = const VerificationMeta(
    'dailyMaxMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyMaxMinutes = GeneratedColumn<int>(
    'daily_max_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifyAtPercentJsonMeta =
      const VerificationMeta('notifyAtPercentJson');
  @override
  late final GeneratedColumn<String> notifyAtPercentJson =
      GeneratedColumn<String>(
        'notify_at_percent_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[80,100]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    targetId,
    dailyMaxMinutes,
    notifyAtPercentJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'limits';
  @override
  VerificationContext validateIntegrity(
    Insertable<LimitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('daily_max_minutes')) {
      context.handle(
        _dailyMaxMinutesMeta,
        dailyMaxMinutes.isAcceptableOrUnknown(
          data['daily_max_minutes']!,
          _dailyMaxMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyMaxMinutesMeta);
    }
    if (data.containsKey('notify_at_percent_json')) {
      context.handle(
        _notifyAtPercentJsonMeta,
        notifyAtPercentJson.isAcceptableOrUnknown(
          data['notify_at_percent_json']!,
          _notifyAtPercentJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LimitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LimitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
      dailyMaxMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_max_minutes'],
      )!,
      notifyAtPercentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_at_percent_json'],
      )!,
    );
  }

  @override
  $LimitsTable createAlias(String alias) {
    return $LimitsTable(attachedDatabase, alias);
  }
}

class LimitRow extends DataClass implements Insertable<LimitRow> {
  final int id;
  final String type;
  final String? targetId;
  final int dailyMaxMinutes;
  final String notifyAtPercentJson;
  const LimitRow({
    required this.id,
    required this.type,
    this.targetId,
    required this.dailyMaxMinutes,
    required this.notifyAtPercentJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    map['daily_max_minutes'] = Variable<int>(dailyMaxMinutes);
    map['notify_at_percent_json'] = Variable<String>(notifyAtPercentJson);
    return map;
  }

  LimitsCompanion toCompanion(bool nullToAbsent) {
    return LimitsCompanion(
      id: Value(id),
      type: Value(type),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
      dailyMaxMinutes: Value(dailyMaxMinutes),
      notifyAtPercentJson: Value(notifyAtPercentJson),
    );
  }

  factory LimitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LimitRow(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      targetId: serializer.fromJson<String?>(json['targetId']),
      dailyMaxMinutes: serializer.fromJson<int>(json['dailyMaxMinutes']),
      notifyAtPercentJson: serializer.fromJson<String>(
        json['notifyAtPercentJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'targetId': serializer.toJson<String?>(targetId),
      'dailyMaxMinutes': serializer.toJson<int>(dailyMaxMinutes),
      'notifyAtPercentJson': serializer.toJson<String>(notifyAtPercentJson),
    };
  }

  LimitRow copyWith({
    int? id,
    String? type,
    Value<String?> targetId = const Value.absent(),
    int? dailyMaxMinutes,
    String? notifyAtPercentJson,
  }) => LimitRow(
    id: id ?? this.id,
    type: type ?? this.type,
    targetId: targetId.present ? targetId.value : this.targetId,
    dailyMaxMinutes: dailyMaxMinutes ?? this.dailyMaxMinutes,
    notifyAtPercentJson: notifyAtPercentJson ?? this.notifyAtPercentJson,
  );
  LimitRow copyWithCompanion(LimitsCompanion data) {
    return LimitRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      dailyMaxMinutes: data.dailyMaxMinutes.present
          ? data.dailyMaxMinutes.value
          : this.dailyMaxMinutes,
      notifyAtPercentJson: data.notifyAtPercentJson.present
          ? data.notifyAtPercentJson.value
          : this.notifyAtPercentJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LimitRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('targetId: $targetId, ')
          ..write('dailyMaxMinutes: $dailyMaxMinutes, ')
          ..write('notifyAtPercentJson: $notifyAtPercentJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, targetId, dailyMaxMinutes, notifyAtPercentJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LimitRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.targetId == this.targetId &&
          other.dailyMaxMinutes == this.dailyMaxMinutes &&
          other.notifyAtPercentJson == this.notifyAtPercentJson);
}

class LimitsCompanion extends UpdateCompanion<LimitRow> {
  final Value<int> id;
  final Value<String> type;
  final Value<String?> targetId;
  final Value<int> dailyMaxMinutes;
  final Value<String> notifyAtPercentJson;
  const LimitsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.targetId = const Value.absent(),
    this.dailyMaxMinutes = const Value.absent(),
    this.notifyAtPercentJson = const Value.absent(),
  });
  LimitsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    this.targetId = const Value.absent(),
    required int dailyMaxMinutes,
    this.notifyAtPercentJson = const Value.absent(),
  }) : type = Value(type),
       dailyMaxMinutes = Value(dailyMaxMinutes);
  static Insertable<LimitRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? targetId,
    Expression<int>? dailyMaxMinutes,
    Expression<String>? notifyAtPercentJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (targetId != null) 'target_id': targetId,
      if (dailyMaxMinutes != null) 'daily_max_minutes': dailyMaxMinutes,
      if (notifyAtPercentJson != null)
        'notify_at_percent_json': notifyAtPercentJson,
    });
  }

  LimitsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String?>? targetId,
    Value<int>? dailyMaxMinutes,
    Value<String>? notifyAtPercentJson,
  }) {
    return LimitsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
      dailyMaxMinutes: dailyMaxMinutes ?? this.dailyMaxMinutes,
      notifyAtPercentJson: notifyAtPercentJson ?? this.notifyAtPercentJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (dailyMaxMinutes.present) {
      map['daily_max_minutes'] = Variable<int>(dailyMaxMinutes.value);
    }
    if (notifyAtPercentJson.present) {
      map['notify_at_percent_json'] = Variable<String>(
        notifyAtPercentJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LimitsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('targetId: $targetId, ')
          ..write('dailyMaxMinutes: $dailyMaxMinutes, ')
          ..write('notifyAtPercentJson: $notifyAtPercentJson')
          ..write(')'))
        .toString();
  }
}

class $SettingsKvTable extends SettingsKv
    with TableInfo<$SettingsKvTable, SettingsKvRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsKvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsKvRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingsKvRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsKvRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsKvTable createAlias(String alias) {
    return $SettingsKvTable(attachedDatabase, alias);
  }
}

class SettingsKvRow extends DataClass implements Insertable<SettingsKvRow> {
  final String key;
  final String value;
  const SettingsKvRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsKvCompanion toCompanion(bool nullToAbsent) {
    return SettingsKvCompanion(key: Value(key), value: Value(value));
  }

  factory SettingsKvRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsKvRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingsKvRow copyWith({String? key, String? value}) =>
      SettingsKvRow(key: key ?? this.key, value: value ?? this.value);
  SettingsKvRow copyWithCompanion(SettingsKvCompanion data) {
    return SettingsKvRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsKvRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsKvRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsKvCompanion extends UpdateCompanion<SettingsKvRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsKvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsKvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingsKvRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsKvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsKvCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsKvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DailyUsageTable dailyUsage = $DailyUsageTable(this);
  late final $AppUsageRowsTable appUsageRows = $AppUsageRowsTable(this);
  late final $LimitsTable limits = $LimitsTable(this);
  late final $SettingsKvTable settingsKv = $SettingsKvTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dailyUsage,
    appUsageRows,
    limits,
    settingsKv,
  ];
}

typedef $$DailyUsageTableCreateCompanionBuilder =
    DailyUsageCompanion Function({
      Value<int> id,
      required DateTime date,
      required int totalMinutes,
    });
typedef $$DailyUsageTableUpdateCompanionBuilder =
    DailyUsageCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<int> totalMinutes,
    });

class $$DailyUsageTableFilterComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyUsageTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyUsageTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyUsageTable> {
  $$DailyUsageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get totalMinutes => $composableBuilder(
    column: $table.totalMinutes,
    builder: (column) => column,
  );
}

class $$DailyUsageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyUsageTable,
          DailyUsageRow,
          $$DailyUsageTableFilterComposer,
          $$DailyUsageTableOrderingComposer,
          $$DailyUsageTableAnnotationComposer,
          $$DailyUsageTableCreateCompanionBuilder,
          $$DailyUsageTableUpdateCompanionBuilder,
          (
            DailyUsageRow,
            BaseReferences<_$AppDatabase, $DailyUsageTable, DailyUsageRow>,
          ),
          DailyUsageRow,
          PrefetchHooks Function()
        > {
  $$DailyUsageTableTableManager(_$AppDatabase db, $DailyUsageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyUsageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyUsageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyUsageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> totalMinutes = const Value.absent(),
              }) => DailyUsageCompanion(
                id: id,
                date: date,
                totalMinutes: totalMinutes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required int totalMinutes,
              }) => DailyUsageCompanion.insert(
                id: id,
                date: date,
                totalMinutes: totalMinutes,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyUsageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyUsageTable,
      DailyUsageRow,
      $$DailyUsageTableFilterComposer,
      $$DailyUsageTableOrderingComposer,
      $$DailyUsageTableAnnotationComposer,
      $$DailyUsageTableCreateCompanionBuilder,
      $$DailyUsageTableUpdateCompanionBuilder,
      (
        DailyUsageRow,
        BaseReferences<_$AppDatabase, $DailyUsageTable, DailyUsageRow>,
      ),
      DailyUsageRow,
      PrefetchHooks Function()
    >;
typedef $$AppUsageRowsTableCreateCompanionBuilder =
    AppUsageRowsCompanion Function({
      Value<int> id,
      required DateTime date,
      required String bundleId,
      required String displayName,
      required int minutes,
      Value<int> sessionCount,
    });
typedef $$AppUsageRowsTableUpdateCompanionBuilder =
    AppUsageRowsCompanion Function({
      Value<int> id,
      Value<DateTime> date,
      Value<String> bundleId,
      Value<String> displayName,
      Value<int> minutes,
      Value<int> sessionCount,
    });

class $$AppUsageRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppUsageRowsTable> {
  $$AppUsageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bundleId => $composableBuilder(
    column: $table.bundleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppUsageRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppUsageRowsTable> {
  $$AppUsageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bundleId => $composableBuilder(
    column: $table.bundleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppUsageRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppUsageRowsTable> {
  $$AppUsageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get bundleId =>
      $composableBuilder(column: $table.bundleId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => column,
  );
}

class $$AppUsageRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppUsageRowsTable,
          AppUsageRow,
          $$AppUsageRowsTableFilterComposer,
          $$AppUsageRowsTableOrderingComposer,
          $$AppUsageRowsTableAnnotationComposer,
          $$AppUsageRowsTableCreateCompanionBuilder,
          $$AppUsageRowsTableUpdateCompanionBuilder,
          (
            AppUsageRow,
            BaseReferences<_$AppDatabase, $AppUsageRowsTable, AppUsageRow>,
          ),
          AppUsageRow,
          PrefetchHooks Function()
        > {
  $$AppUsageRowsTableTableManager(_$AppDatabase db, $AppUsageRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppUsageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppUsageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppUsageRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> bundleId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int> sessionCount = const Value.absent(),
              }) => AppUsageRowsCompanion(
                id: id,
                date: date,
                bundleId: bundleId,
                displayName: displayName,
                minutes: minutes,
                sessionCount: sessionCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime date,
                required String bundleId,
                required String displayName,
                required int minutes,
                Value<int> sessionCount = const Value.absent(),
              }) => AppUsageRowsCompanion.insert(
                id: id,
                date: date,
                bundleId: bundleId,
                displayName: displayName,
                minutes: minutes,
                sessionCount: sessionCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppUsageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppUsageRowsTable,
      AppUsageRow,
      $$AppUsageRowsTableFilterComposer,
      $$AppUsageRowsTableOrderingComposer,
      $$AppUsageRowsTableAnnotationComposer,
      $$AppUsageRowsTableCreateCompanionBuilder,
      $$AppUsageRowsTableUpdateCompanionBuilder,
      (
        AppUsageRow,
        BaseReferences<_$AppDatabase, $AppUsageRowsTable, AppUsageRow>,
      ),
      AppUsageRow,
      PrefetchHooks Function()
    >;
typedef $$LimitsTableCreateCompanionBuilder =
    LimitsCompanion Function({
      Value<int> id,
      required String type,
      Value<String?> targetId,
      required int dailyMaxMinutes,
      Value<String> notifyAtPercentJson,
    });
typedef $$LimitsTableUpdateCompanionBuilder =
    LimitsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String?> targetId,
      Value<int> dailyMaxMinutes,
      Value<String> notifyAtPercentJson,
    });

class $$LimitsTableFilterComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyMaxMinutes => $composableBuilder(
    column: $table.dailyMaxMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyAtPercentJson => $composableBuilder(
    column: $table.notifyAtPercentJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LimitsTableOrderingComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyMaxMinutes => $composableBuilder(
    column: $table.dailyMaxMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyAtPercentJson => $composableBuilder(
    column: $table.notifyAtPercentJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LimitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<int> get dailyMaxMinutes => $composableBuilder(
    column: $table.dailyMaxMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notifyAtPercentJson => $composableBuilder(
    column: $table.notifyAtPercentJson,
    builder: (column) => column,
  );
}

class $$LimitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LimitsTable,
          LimitRow,
          $$LimitsTableFilterComposer,
          $$LimitsTableOrderingComposer,
          $$LimitsTableAnnotationComposer,
          $$LimitsTableCreateCompanionBuilder,
          $$LimitsTableUpdateCompanionBuilder,
          (LimitRow, BaseReferences<_$AppDatabase, $LimitsTable, LimitRow>),
          LimitRow,
          PrefetchHooks Function()
        > {
  $$LimitsTableTableManager(_$AppDatabase db, $LimitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LimitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LimitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LimitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<int> dailyMaxMinutes = const Value.absent(),
                Value<String> notifyAtPercentJson = const Value.absent(),
              }) => LimitsCompanion(
                id: id,
                type: type,
                targetId: targetId,
                dailyMaxMinutes: dailyMaxMinutes,
                notifyAtPercentJson: notifyAtPercentJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                Value<String?> targetId = const Value.absent(),
                required int dailyMaxMinutes,
                Value<String> notifyAtPercentJson = const Value.absent(),
              }) => LimitsCompanion.insert(
                id: id,
                type: type,
                targetId: targetId,
                dailyMaxMinutes: dailyMaxMinutes,
                notifyAtPercentJson: notifyAtPercentJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LimitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LimitsTable,
      LimitRow,
      $$LimitsTableFilterComposer,
      $$LimitsTableOrderingComposer,
      $$LimitsTableAnnotationComposer,
      $$LimitsTableCreateCompanionBuilder,
      $$LimitsTableUpdateCompanionBuilder,
      (LimitRow, BaseReferences<_$AppDatabase, $LimitsTable, LimitRow>),
      LimitRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsKvTableCreateCompanionBuilder =
    SettingsKvCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsKvTableUpdateCompanionBuilder =
    SettingsKvCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsKvTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsKvTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsKvTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsKvTable> {
  $$SettingsKvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsKvTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsKvTable,
          SettingsKvRow,
          $$SettingsKvTableFilterComposer,
          $$SettingsKvTableOrderingComposer,
          $$SettingsKvTableAnnotationComposer,
          $$SettingsKvTableCreateCompanionBuilder,
          $$SettingsKvTableUpdateCompanionBuilder,
          (
            SettingsKvRow,
            BaseReferences<_$AppDatabase, $SettingsKvTable, SettingsKvRow>,
          ),
          SettingsKvRow,
          PrefetchHooks Function()
        > {
  $$SettingsKvTableTableManager(_$AppDatabase db, $SettingsKvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsKvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsKvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsKvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsKvCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsKvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsKvTable,
      SettingsKvRow,
      $$SettingsKvTableFilterComposer,
      $$SettingsKvTableOrderingComposer,
      $$SettingsKvTableAnnotationComposer,
      $$SettingsKvTableCreateCompanionBuilder,
      $$SettingsKvTableUpdateCompanionBuilder,
      (
        SettingsKvRow,
        BaseReferences<_$AppDatabase, $SettingsKvTable, SettingsKvRow>,
      ),
      SettingsKvRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DailyUsageTableTableManager get dailyUsage =>
      $$DailyUsageTableTableManager(_db, _db.dailyUsage);
  $$AppUsageRowsTableTableManager get appUsageRows =>
      $$AppUsageRowsTableTableManager(_db, _db.appUsageRows);
  $$LimitsTableTableManager get limits =>
      $$LimitsTableTableManager(_db, _db.limits);
  $$SettingsKvTableTableManager get settingsKv =>
      $$SettingsKvTableTableManager(_db, _db.settingsKv);
}
