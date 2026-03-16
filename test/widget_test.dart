import 'package:flutter_test/flutter_test.dart';
import 'package:smart_construction_worker_management_system/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartConstructApp());
    expect(find.text('SmartConstruct'), findsOneWidget);
  });
}
