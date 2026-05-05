import 'package:flutter/foundation.dart';
import '../brainrot_level.dart';
import 'app_usage.dart';

@immutable
class BrainrotState {
  const BrainrotState({
    required this.date,
    required this.totalScreenTime,
    required this.topApps,
    required this.level,
  });

  final DateTime date;
  final Duration totalScreenTime;
  final List<AppUsage> topApps;
  final BrainrotLevel level;
}
