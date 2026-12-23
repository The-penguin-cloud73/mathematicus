import 'package:flutter_test/flutter_test.dart';
import 'package:mathematicus/main.dart';

void main() {
  testWidgets('Home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MathematicusApp());

    expect(find.textContaining('Talasia Curriculum'), findsOneWidget);
  });
}