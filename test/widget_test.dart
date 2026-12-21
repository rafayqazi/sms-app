import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_app/data/school_store.dart';
import 'package:todo_app/main.dart';

Future<void> _loginAsAdmin(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('role-admin')));
  await tester.tap(find.byKey(const Key('role-admin')));
  await tester.enterText(find.byKey(const Key('login-username')), 'admin');
  await tester.enterText(find.byKey(const Key('login-password')), 'admin');
  await tester.ensureVisible(find.byKey(const Key('login-button')));
  await tester.tap(find.byKey(const Key('login-button')));
  await tester.pumpAndSettle();
}

Future<void> _openSection(WidgetTester tester, String section) async {
  await tester.tap(find.byKey(const Key('school-menu')));
  await tester.pumpAndSettle();
  final navigationItem = find.byKey(Key('nav-$section'));
  await tester.ensureVisible(navigationItem);
  await tester.tap(navigationItem);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('requires valid credentials to open school dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));

    expect(find.text('AR Software Solutions'), findsOneWidget);
    expect(find.byKey(const Key('login-school-code')), findsNothing);
    await tester.tap(find.byKey(const Key('role-student')));
    await tester.pumpAndSettle();
    expect(find.text('GR Number or Email'), findsOneWidget);
    expect(find.text('Student Portal'), findsOneWidget);
    await tester.tap(find.byKey(const Key('role-admin')));

    await tester.enterText(find.byKey(const Key('login-username')), 'wrong');
    await tester.enterText(find.byKey(const Key('login-password')), 'wrong');
    await tester.ensureVisible(find.byKey(const Key('login-button')));
    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(find.text('Total students'), findsNothing);

    await _loginAsAdmin(tester);
    expect(find.text('Good morning, Admin 👋'), findsOneWidget);
    expect(find.text('Total students'), findsOneWidget);
    expect(find.text('Attendance overview'), findsOneWidget);
    expect(find.text("Today's schedule"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upcoming events'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Upcoming events'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('animates the dashboard when login succeeds', (tester) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await tester.enterText(find.byKey(const Key('login-username')), 'admin');
    await tester.enterText(find.byKey(const Key('login-password')), 'admin');
    await tester.ensureVisible(find.byKey(const Key('login-button')));
    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    final transition = tester.widget<FadeTransition>(
      find.byKey(const Key('dashboard-entry-transition')),
    );
    expect(transition.opacity.value, lessThan(1));

    await tester.pumpAndSettle();
    expect(find.text('Good morning, Admin 👋'), findsOneWidget);
  });

  testWidgets('navigates between students, teachers, and attendance', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);

    await _openSection(tester, 'students');
    expect(find.text('Ayesha Khan'), findsOneWidget);

    await _openSection(tester, 'teachers');
    expect(find.text('Mathematics'), findsOneWidget);

    await _openSection(tester, 'attendance');
    expect(find.text('Present'), findsWidgets);
    expect(find.byKey(const Key('toggle-ST-1001')), findsOneWidget);
  });

  testWidgets('can add a student from the student register', (tester) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'students');

    await tester.tap(find.byKey(const Key('add-student')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-student-name')),
      'Noor Hassan',
    );
    await tester.enterText(
      find.byKey(const Key('new-student-gr-number')),
      'GR-1007',
    );
    await tester.tap(find.byKey(const Key('new-student-dob')));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-student-father-name')),
      'Ali Hassan',
    );
    await tester.enterText(
      find.byKey(const Key('new-student-father-cnic')),
      '1234567890123',
    );
    await tester.enterText(
      find.byKey(const Key('new-student-father-contact')),
      '03001234567',
    );
    await tester.tap(find.byKey(const Key('confirm-add-student')));
    await tester.pumpAndSettle();

    expect(find.text('Noor Hassan'), findsOneWidget);
    expect(find.textContaining('GR-1007'), findsOneWidget);
  });

  testWidgets('can edit and confirm deletion of a student', (tester) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'students');

    final editAction = find.byKey(const Key('edit-student-GR-1001'));
    await tester.ensureVisible(editAction);
    await tester.pumpAndSettle();
    await tester.tap(editAction);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-student-name')),
      'Ayesha Khan Updated',
    );
    await tester.ensureVisible(find.byKey(const Key('confirm-add-student')));
    await tester.tap(find.byKey(const Key('confirm-add-student')));
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Khan Updated'), findsOneWidget);

    final deleteAction = find.byKey(const Key('delete-student-GR-1001'));
    await tester.ensureVisible(deleteAction);
    await tester.pumpAndSettle();
    await tester.tap(deleteAction);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Khan Updated'), findsOneWidget);

    await tester.ensureVisible(deleteAction);
    await tester.pumpAndSettle();
    await tester.tap(deleteAction);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-student')));
    await tester.pumpAndSettle();
    expect(find.text('Ayesha Khan Updated'), findsNothing);
  });

  testWidgets('promotes classes and moves tenth grade students to Alumni', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'students');

    final firstPromotion = find.byKey(const Key('promote-student-GR-1001'));
    await tester.ensureVisible(firstPromotion);
    await tester.pumpAndSettle();
    await tester.tap(firstPromotion);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-promote-student')));
    await tester.pumpAndSettle();
    expect(find.text('Grade 9-A'), findsNWidgets(2));

    final tenthGradePromotion = find.byKey(
      const Key('promote-student-GR-1006'),
    );
    await tester.ensureVisible(tenthGradePromotion);
    await tester.pumpAndSettle();
    await tester.tap(tenthGradePromotion);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-promote-student')));
    await tester.pumpAndSettle();
    expect(find.text('Alumni'), findsNWidgets(2));
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('promote-student-GR-1006')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('promotes named classes from Kachi to One and Two', (
    tester,
  ) async {
    final store = MemorySchoolStore();
    await store.addStudent(
      StudentRecord(
        name: 'Kachi Student',
        grade: 'Kachi',
        rollNumber: 'ST-KACHI',
        guardian: 'Parent',
        grNumber: 'GR-KACHI',
      ),
    );
    await tester.pumpWidget(SchoolApp(store: store));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'students');

    final promoteAction = find.byKey(const Key('promote-student-GR-KACHI'));
    await tester.ensureVisible(promoteAction);
    await tester.pumpAndSettle();
    await tester.tap(promoteAction);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-promote-student')));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);

    await tester.ensureVisible(promoteAction);
    await tester.pumpAndSettle();
    await tester.tap(promoteAction);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-promote-student')));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
  });

  testWidgets('student admission dialog fits an Android-sized screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'students');
    await tester.tap(find.byKey(const Key('add-student')));
    await tester.pumpAndSettle();

    expect(find.text('Student admission'), findsOneWidget);
    expect(find.byKey(const Key('confirm-add-student')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('attendance can be toggled and admin can log out', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'attendance');

    final attendanceChip = find.byKey(const Key('toggle-ST-1001'));
    expect(tester.widget<FilterChip>(attendanceChip).selected, isTrue);
    await tester.tap(attendanceChip);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(attendanceChip).selected, isFalse);

    await tester.tap(find.byKey(const Key('school-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('school-logout')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-username')), findsOneWidget);
  });

  testWidgets('fee module records a payment in the demo register', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'fees');

    expect(find.text('Fees & billing'), findsWidgets);
    await tester.tap(find.byKey(const Key('action-fees')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('module-record-title')),
      'Noor Hassan · tuition',
    );
    await tester.enterText(
      find.byKey(const Key('module-record-details')),
      'Rs. 5,000',
    );
    await tester.tap(find.byKey(const Key('confirm-module-record')));
    await tester.pumpAndSettle();

    expect(find.text('Noor Hassan · tuition'), findsOneWidget);
    expect(find.textContaining('Paid'), findsWidgets);
  });

  testWidgets('school assistant answers from the sample student register', (
    tester,
  ) async {
    await tester.pumpWidget(SchoolApp(store: MemorySchoolStore()));
    await _loginAsAdmin(tester);
    await _openSection(tester, 'assistant');

    await tester.tap(find.byKey(const Key('action-assistant')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('assistant-question')),
      'How many students are enrolled?',
    );
    await tester.tap(find.byKey(const Key('assistant-submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('The sample register contains 6 students.'),
      findsOneWidget,
    );
  });
}
