import 'package:flutter_test/flutter_test.dart';
import 'package:kredora/main.dart';

void main() {
  testWidgets('KREDORA smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KredoraApp());
    await tester.pump(const Duration(milliseconds: 2500));
  });
}
