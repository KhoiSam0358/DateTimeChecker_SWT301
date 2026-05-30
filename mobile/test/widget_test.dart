import 'package:flutter_test/flutter_test.dart';
import 'package:date_time_checker/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const DateTimeCheckerApp());
    expect(find.text('Date Time'), findsOneWidget);
    expect(find.text('Checker'), findsOneWidget);
  });
}
