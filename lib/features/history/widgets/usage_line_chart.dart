import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class UsageLineChart extends StatelessWidget {
  const UsageLineChart({
    super.key,
    required this.minutes,
    required this.goalMinutes,
    required this.dayLabels,
  });

  final List<int> minutes;
  final int goalMinutes;
  final List<String> dayLabels;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < minutes.length; i++)
        FlSpot(i.toDouble(), minutes[i] / 60.0),
    ];
    final maxY =
        (minutes.reduce((a, b) => a > b ? a : b) / 60.0).ceilToDouble() + 1;

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: const FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 2,
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, _) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    dayLabels[value
                        .toInt()
                        .clamp(0, dayLabels.length - 1)],
                    style: const TextStyle(fontSize: 9),
                  ),
                ),
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: goalMinutes / 60.0,
                dashArray: const [4, 3],
                color: Colors.grey,
                label: HorizontalLineLabel(
                  show: true,
                  labelResolver: (_) => 'goal',
                ),
              ),
            ],
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: const Color(0xFF4A90E2),
              barWidth: 2.5,
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0x1A4A90E2),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 4,
                  color: spot.y * 60 > goalMinutes
                      ? const Color(0xFFC0392B)
                      : const Color(0xFF4A90E2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
