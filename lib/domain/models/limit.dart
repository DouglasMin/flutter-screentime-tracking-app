import 'package:flutter/foundation.dart';

enum LimitType { app, category, total }

@immutable
class Limit {
  const Limit({
    required this.type,
    required this.targetId,
    required this.dailyMax,
    required this.notifyAtPercent,
  });

  final LimitType type;

  /// bundleId for [LimitType.app], category name for [LimitType.category],
  /// `null` for [LimitType.total].
  final String? targetId;

  final Duration dailyMax;

  /// Subset of {50, 80, 100} — when crossed, fires a notification.
  final List<int> notifyAtPercent;
}
