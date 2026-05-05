import 'package:flutter/foundation.dart';

@immutable
class StudyTarget {
  const StudyTarget({
    required this.dailyMin,
    required this.offsetBrainrot,
  });

  final Duration dailyMin;
  final bool offsetBrainrot;
}
