import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/brainrot_calculator.dart';
import '../../domain/models/brainrot_state.dart';

final mockWeekProvider = Provider<List<BrainrotState>>((ref) {
  const totals = [
    Duration(hours: 4),
    Duration(hours: 5, minutes: 30),
    Duration(hours: 8),
    Duration(hours: 4, minutes: 48),
    Duration(hours: 9),
    Duration(hours: 10),
    Duration(hours: 6, minutes: 30),
  ];
  return List<BrainrotState>.generate(7, (i) {
    final date = DateTime(2026, 4, 27).add(Duration(days: i));
    return BrainrotState(
      date: date,
      totalScreenTime: totals[i],
      topApps: const [],
      level: BrainrotCalculator.defaultScale.levelFor(totals[i]),
    );
  });
});
