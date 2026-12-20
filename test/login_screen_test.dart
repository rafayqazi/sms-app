import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('login can scroll on a short phone screen', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: LoginPage(onLogin: () async {})));
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const Key('login-page-scroll-view')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    await tester.ensureVisible(find.byKey(const Key('login-button')));
    expect(scrollable.position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the school login design and explains unavailable OTP', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginPage(onLogin: () async {})));

    expect(find.text('AR Software Solutions'), findsOneWidget);
    expect(
      find.text('Aqsa Higher Secondary School • Management System'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('role-admin')), findsOneWidget);
    expect(find.byKey(const Key('login-method-otp')), findsOneWidget);
    final usernameField = tester.widget<TextField>(
      find.byKey(const Key('login-username')),
    );
    expect(usernameField.decoration!.hintStyle!.fontSize, 11);
    expect(usernameField.style!.fontFamily, 'InstrumentSans');
    final brandHeading = tester.widget<Text>(
      find.text('AR Software Solutions'),
    );
    expect(brandHeading.style!.fontFamily, 'Alata');

    await tester.tap(find.byKey(const Key('login-method-otp')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-phone')), findsOneWidget);
    expect(find.byKey(const Key('login-password')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('send-login-otp')));
    await tester.tap(find.byKey(const Key('send-login-otp')));
    await tester.pumpAndSettle();
    expect(
      find.text('Mobile OTP sign-in is not configured for this demo.'),
      findsOneWidget,
    );
  });
}
