import 'package:flutter/material.dart';

import '../../../core/format/duration_format.dart';
import '../../../domain/models/limit.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.limit,
    required this.usedToday,
    this.onDelete,
  });

  final Limit limit;
  final Duration usedToday;
  final VoidCallback? onDelete;

  String get _label {
    switch (limit.type) {
      case LimitType.app:
        return limit.targetId ?? 'App';
      case LimitType.category:
        return limit.targetId ?? 'Category';
      case LimitType.total:
        return 'All apps (total)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio =
        (usedToday.inMinutes / limit.dailyMax.inMinutes).clamp(0.0, 1.5);
    final overGoal = ratio >= 1;
    final closeToGoal = ratio >= 0.8;
    final colour = overGoal
        ? Colors.red
        : (closeToGoal ? Colors.amber : Colors.green);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'limit ${formatHm(limit.dailyMax)} / day',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0).toDouble(),
                color: colour,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatHm(usedToday)} today',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                Text(
                  overGoal
                      ? '+${formatHm(usedToday - limit.dailyMax)} past limit'
                      : '${formatHm(limit.dailyMax - usedToday)} left',
                  style: TextStyle(
                    fontSize: 11,
                    color: overGoal ? Colors.red : Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
