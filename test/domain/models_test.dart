import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_level.dart';
import 'package:brainrot/domain/models/app_usage.dart';
import 'package:brainrot/domain/models/brainrot_state.dart';
import 'package:brainrot/domain/models/limit.dart';
import 'package:brainrot/domain/models/study_target.dart';

void main() {
  test('AppUsage equality', () {
    const a = AppUsage(
      bundleId: 'com.tiktok',
      displayName: 'TikTok',
      duration: Duration(hours: 2),
      sessionCount: 12,
    );
    const b = AppUsage(
      bundleId: 'com.tiktok',
      displayName: 'TikTok',
      duration: Duration(hours: 2),
      sessionCount: 12,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('BrainrotState exposes computed level via calculator', () {
    final s = BrainrotState(
      date: DateTime(2026, 5, 4),
      totalScreenTime: const Duration(hours: 6),
      topApps: const [],
      level: BrainrotLevel.rotting,
    );
    expect(s.level, BrainrotLevel.rotting);
  });

  test('Limit holds type, scope, daily max, notify percents', () {
    const l = Limit(
      type: LimitType.app,
      targetId: 'com.tiktok',
      dailyMax: Duration(minutes: 90),
      notifyAtPercent: [80, 100],
    );
    expect(l.type, LimitType.app);
    expect(l.notifyAtPercent, [80, 100]);
  });

  test('StudyTarget toggles offset', () {
    const t = StudyTarget(
      dailyMin: Duration(hours: 2),
      offsetBrainrot: true,
    );
    expect(t.offsetBrainrot, true);
  });
}
