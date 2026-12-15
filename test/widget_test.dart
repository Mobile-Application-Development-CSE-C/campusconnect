import 'package:flutter_test/flutter_test.dart';
import 'package:online_campus_management/main.dart';

void main() {
  testWidgets('Campus Connect test', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusConnect());

    expect(find.text('Campus Connect'), findsOneWidget);
  });
}