import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('default thresholds when unset', () async {
    final t = await repo.getThresholdsMinutes();
    expect(t, [60, 180, 300, 480]);
  });

  test('save + load custom thresholds', () async {
    await repo.setThresholdsMinutes([45, 120, 240, 360]);
    expect(await repo.getThresholdsMinutes(), [45, 120, 240, 360]);
  });

  test('study offset toggle defaults to false', () async {
    expect(await repo.getStudyOffsetEnabled(), false);
    await repo.setStudyOffsetEnabled(true);
    expect(await repo.getStudyOffsetEnabled(), true);
  });

  test('onboarding complete flag defaults to false', () async {
    expect(await repo.getOnboardingComplete(), false);
    await repo.setOnboardingComplete(true);
    expect(await repo.getOnboardingComplete(), true);
  });
}
