import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainrot/app.dart';

void main() {
  testWidgets('app boots and shows the title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BrainrotApp()));
    expect(find.text('Brainrot'), findsOneWidget);
  });
}
