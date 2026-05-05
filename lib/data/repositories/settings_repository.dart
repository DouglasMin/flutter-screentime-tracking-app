import 'dart:convert';

import '../db/database.dart';

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  static const _thresholdsKey = 'brainrot_thresholds_minutes';
  static const _studyOffsetKey = 'study_offset_enabled';
  static const _onboardingCompleteKey = 'onboarding_complete';

  Future<List<int>> getThresholdsMinutes() async {
    final v = await _get(_thresholdsKey);
    if (v == null) return const [60, 180, 300, 480];
    return (jsonDecode(v) as List).cast<int>();
  }

  Future<void> setThresholdsMinutes(List<int> v) =>
      _put(_thresholdsKey, jsonEncode(v));

  Future<bool> getStudyOffsetEnabled() async {
    final v = await _get(_studyOffsetKey);
    return v == 'true';
  }

  Future<void> setStudyOffsetEnabled(bool v) =>
      _put(_studyOffsetKey, v.toString());

  Future<bool> getOnboardingComplete() async {
    final v = await _get(_onboardingCompleteKey);
    return v == 'true';
  }

  Future<void> setOnboardingComplete(bool v) =>
      _put(_onboardingCompleteKey, v.toString());

  Future<String?> _get(String key) async {
    final row = await (_db.select(_db.settingsKv)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> _put(String key, String value) async {
    await _db.into(_db.settingsKv).insertOnConflictUpdate(
          SettingsKvCompanion.insert(key: key, value: value),
        );
  }
}
