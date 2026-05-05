import 'package:flutter/foundation.dart';

@immutable
class AppUsage {
  const AppUsage({
    required this.bundleId,
    required this.displayName,
    required this.duration,
    required this.sessionCount,
  });

  final String bundleId;
  final String displayName;
  final Duration duration;
  final int sessionCount;

  @override
  bool operator ==(Object other) =>
      other is AppUsage &&
      other.bundleId == bundleId &&
      other.displayName == displayName &&
      other.duration == duration &&
      other.sessionCount == sessionCount;

  @override
  int get hashCode =>
      Object.hash(bundleId, displayName, duration, sessionCount);
}
