import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('login has no scroll view on a short phone screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: LoginPage(onLogin: () async {})));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-page-scroll-view')), findsNothing);
    expect(find.byKey(const Key('login-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows password-only school login design', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(onLogin: () async {})));

    expect(find.text('AR Software Solutions'), findsOneWidget);
    expect(find.byKey(const Key('login-language-toggle')), findsNothing);
    expect(
      find.text('Aqsa Higher Secondary School • Management System'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('role-admin')), findsOneWidget);
    expect(find.byKey(const Key('login-method-otp')), findsNothing);
    expect(find.byKey(const Key('login-method-password')), findsNothing);
    expect(find.byKey(const Key('login-phone')), findsNothing);
    expect(find.byKey(const Key('login-password')), findsOneWidget);
    final usernameField = tester.widget<TextField>(
      find.byKey(const Key('login-username')),
    );
    expect(usernameField.decoration!.hintStyle!.fontSize, 11);
    expect(usernameField.style!.fontFamily, 'InstrumentSans');
    final brandHeading = tester.widget<Text>(
      find.text('AR Software Solutions'),
    );
    expect(brandHeading.style!.fontFamily, 'Alata');
  });
}
