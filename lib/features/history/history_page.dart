import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/duration_format.dart';
import 'mock_top_apps_provider.dart';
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
    final topApps = ref.watch(mockWeeklyTopAppsProvider);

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
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'TOP APPS · THIS WEEK',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 0.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < topApps.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.apps),
                    title: Text(topApps[i].displayName),
                    subtitle: Text(
                      'avg ${formatHm(Duration(minutes: topApps[i].duration.inMinutes ~/ 7))} / day',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatHm(topApps[i].duration),
                          style:
                              const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                    onTap: () => context.go(
                      '/history/app/${topApps[i].bundleId}',
                    ),
                  ),
                ],
              ],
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
