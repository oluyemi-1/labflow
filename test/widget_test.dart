import 'package:flutter_test/flutter_test.dart';
import 'package:labflow_animation/main.dart';

void main() {
  testWidgets('App renders intro screen', (WidgetTester tester) async {
    await tester.pumpWidget(const LabFlowAnimationApp());
    expect(find.text('Flow'), findsOneWidget);
    expect(find.text('Begin Walkthrough'), findsOneWidget);
  });
}
