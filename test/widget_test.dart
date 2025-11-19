import 'package:flutter_test/flutter_test.dart';

import 'package:calendar/main.dart';

void main() {
  testWidgets('Calendar app renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CalendarApp());

    // Verify that the app title is present
    expect(find.text('Calendar'), findsOneWidget);
  });
}
