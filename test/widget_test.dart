import 'package:flutter_test/flutter_test.dart';

import 'package:thesis_se/main.dart';

void main() {
  testWidgets('App boots to login or home screen', (WidgetTester tester) async {
    await tester.pumpWidget(KinderEduApp());
    // Fixed pumps instead of pumpAndSettle: the app runs repeating
    // animations that never settle.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    // Either the login form or the home screen should be showing.
    expect(
      find.text("What's your name?").evaluate().isNotEmpty,
      isTrue,
      reason: 'Expected to find the login form after boot',
    );
  });
}
