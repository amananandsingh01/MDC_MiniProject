// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:bloodconnect/main.dart';
import 'package:bloodconnect/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App starts on the login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BloodConnectApp());

    expect(find.text('BloodConnect'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('New here? Register'), findsOneWidget);
  });

  test('Login rejects weak passwords and account lockout activates', () {
    final store = AppStore.I;
    store.logout();

    expect(store.login('user@example.com', 'weak'), isNotNull);
    for (var i = 0; i < 4; i++) {
      store.login('user@example.com', 'weak');
    }

    expect(
      store.login('user@example.com', 'StrongPass1'),
      contains('Too many attempts'),
    );
  });
}
