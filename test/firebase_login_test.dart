import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('Firebase login submits the entered email and password', (
    tester,
  ) async {
    String? submittedEmail;
    String? submittedPassword;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onLogin: () async {},
          onFirebaseLogin: (email, password) async {
            submittedEmail = email;
            submittedPassword = password;
          },
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('login-username')),
      'admin@example.com',
    );
    await tester.enterText(find.byKey(const Key('login-password')), 'secret');
    await tester.tap(find.byKey(const Key('firebase-login-button')));
    await tester.pumpAndSettle();

    expect(submittedEmail, 'admin@example.com');
    expect(submittedPassword, 'secret');
  });

  testWidgets(
    'Firebase login fits a typical Android screen without scrolling',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: LoginPage(
            onLogin: () async {},
            onFirebaseLogin: (email, password) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('firebase-login-button')), findsOneWidget);
      expect(tester.takeException(), isNull);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.maxScrollExtent, 0);
    },
  );
}
