import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/history/widgets/usage_line_chart.dart';

void main() {
  testWidgets('renders without crashing for 7 points', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: UsageLineChart(
            minutes: [240, 330, 480, 288, 540, 600, 390],
            goalMinutes: 300,
            dayLabels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
  });
}
