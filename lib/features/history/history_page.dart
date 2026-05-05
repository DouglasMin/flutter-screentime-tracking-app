import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/duration_format.dart';
import 'mock_week_provider.dart';
import 'widgets/usage_line_chart.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});
  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  int _rangeIdx = 1; // 0=Day 1=Week 2=Month

  @override
  Widget build(BuildContext context) {
    final week = ref.watch(mockWeekProvider);
    final total = week.fold<Duration>(
      Duration.zero,
      (a, b) => a + b.totalScreenTime,
    );
    final avg = Duration(minutes: total.inMinutes ~/ week.length);
    final peak = week.reduce(
      (a, b) => a.totalScreenTime > b.totalScreenTime ? a : b,
    );
    final daysUnderGoal =
        week.where((s) => s.totalScreenTime.inMinutes < 300).length;

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Day')),
              ButtonSegment(value: 1, label: Text('Week')),
              ButtonSegment(value: 2, label: Text('Month')),
            ],
            selected: {_rangeIdx},
            onSelectionChanged: (s) => setState(() => _rangeIdx = s.first),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This week',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    formatHm(total),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  UsageLineChart(
                    minutes: week
                        .map((s) => s.totalScreenTime.inMinutes)
                        .toList(),
                    goalMinutes: 300,
                    dayLabels: const [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatCell(label: 'Daily avg', value: formatHm(avg)),
                      _StatCell(
                        label: 'Peak',
                        value: formatHm(peak.totalScreenTime),
                      ),
                      _StatCell(
                        label: 'Days under goal',
                        value: '$daysUnderGoal / 7',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: Colors.grey),
            ),
          ],
        ),
      );
}
