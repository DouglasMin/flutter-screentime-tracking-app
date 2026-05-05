import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/providers/providers.dart';

final thresholdsProvider = FutureProvider<List<int>>((ref) async {
  return ref.watch(settingsRepositoryProvider).getThresholdsMinutes();
});

final studyOffsetEnabledProvider = FutureProvider<bool>((ref) async {
  return ref.watch(settingsRepositoryProvider).getStudyOffsetEnabled();
});

typedef SetThresholdsFn = Future<void> Function(List<int> minutes);
typedef SetStudyOffsetFn = Future<void> Function(bool enabled);

final setThresholdsProvider = Provider<SetThresholdsFn>((ref) {
  return (List<int> v) async {
    await ref.read(settingsRepositoryProvider).setThresholdsMinutes(v);
    ref.invalidate(thresholdsProvider);
  };
});

final setStudyOffsetProvider = Provider<SetStudyOffsetFn>((ref) {
  return (bool v) async {
    await ref.read(settingsRepositoryProvider).setStudyOffsetEnabled(v);
    ref.invalidate(studyOffsetEnabledProvider);
  };
});
