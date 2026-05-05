import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/home/home_page.dart';

void main() {
  testWidgets(
    'Home shows level emoji, screen time, and top app names',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomePage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('😩'), findsOneWidget); // Rotting (5h23m)
      expect(find.text('5h 23m'), findsOneWidget);
      expect(find.text('TikTok'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('YouTube'), findsOneWidget);
    },
  );
}
