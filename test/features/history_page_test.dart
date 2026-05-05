import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/history/history_page.dart';

void main() {
  testWidgets(
    'History shows weekly total + Day/Week/Month segments',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HistoryPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
      // total of mocks: 4+5.5+8+4.8+9+10+6.5 = 47h 48m
      expect(find.text('47h 48m'), findsOneWidget);
    },
  );
}
