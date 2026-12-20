# TaleemHub Project Guide

This is the high-level map for AI agents and maintainers. Read it first to
understand the app's structure and main flows; open source files only when
changing or verifying the relevant behavior.

## Project at a glance

- Flutter/Dart school-management demo. The package is `todo_app`; the UI is
  branded **TaleemHub**.
- The app is a single Dart library rooted at `lib/main.dart`. Screen files are
  included with Dart `part` directives rather than imported as independent
  libraries.
- Student records and attendance use local SQLite on Android and iOS; web and
  other platforms use in-memory sample data.
- PHP API mode loads students from `sms-online/api/mobile.php` after login
  through `sms-online/api/mobile_auth.php`. This is a read-only integration:
  add/edit/delete/attendance mutations require matching PHP mobile endpoints.
- Other school modules are mostly demo UI and are not persisted.

## Source map

```text
lib/
  main.dart                       App bootstrap, theme, routes, parts
  data/
    school_store.dart             Student model, store contract, persistence
  screens/
    login_screen.dart              Demo admin login
    school_dashboard.dart          Dashboard state and student/attendance flow
    dashboard_screen.dart          Dashboard overview
    students_screen.dart           Student register UI
    student_admission_screen.dart Admission form and validation
    attendance_screen.dart         Attendance UI
    teachers_screen.dart           Teacher directory
    staff_screen.dart              Staff/payroll demo
    fees_screen.dart               Fees demo
    exams_screen.dart              Exams/results demo
    certificates_screen.dart       Certificates demo
    parents_screen.dart             Parent portal demo
    book_bank_screen.dart           Book bank demo
    inventory_screen.dart           Inventory demo
    expenses_screen.dart            Expenses demo
    reports_screen.dart             Reports demo
    settings_screen.dart            Settings/backup demo
    assistant_screen.dart           Sample-data assistant
    school_models.dart              Shared models and module definitions
    shared_components.dart          Reusable screen components
    module_screens.dart             Shared module UI
test/
  login_screen_test.dart             Responsive login screen layout
  school_store_test.dart             Store CRUD
  widget_test.dart                   Navigation and demo workflow tests
```

## App startup, login, and navigation

1. `main()` in `lib/main.dart` starts the app without remote service
   initialization.
2. `SchoolApp` owns a `SchoolStore`, defines `/login` and `/dashboard`, and
   injects the store into `SchoolDashboard`. Tests can inject
   `MemorySchoolStore`.
3. `LoginPage` accepts the demo credentials `admin` / `admin` and opens the
   dashboard.
4. Only the Admin role is supported. Parent, Student, and Teacher options are
   demo placeholders.

## Student and attendance data flow

`SchoolStore` in `lib/data/school_store.dart` is the persistence boundary.
`createDefaultSchoolStore()` selects `SqliteSchoolStore` on Android and iOS,
and `MemorySchoolStore` on web and other platforms.

The admission flow is:

1. `students_screen.dart` opens `AddStudentDialog` from
   `student_admission_screen.dart`.
2. The form validates the fields and returns a `StudentRecord`.
3. `_addStudent()` in `school_dashboard.dart` creates the display roll number
   and calls `SchoolStore.addStudent()`.
4. On Android and iOS, SQLite stores student records locally; duplicate GR
   numbers are rejected. Errors are shown in a snackbar.

The Students page displays a horizontally scrollable table with edit, confirmed
delete, and promote actions. Edits keep the GR number fixed as the record key.
Promotion follows Kachi → One → Two → Three → Four →
Five → Six → Seven → Eight → Nine → Ten → Alumni; numeric grades such as
`Grade 8-A` keep their prefix and section suffix. Students moved to Alumni also
receive `studentStatus: Alumni`. CRUD and promotion use the same `SchoolStore` methods
on SQLite and memory stores.

At startup, `_loadSavedStudents()` loads stored students. If the selected store
is empty, the dashboard seeds its built-in sample records. `saveAttendance()`
updates each student's local `is_present` value; it is not a per-day attendance
history.

## Development and verification

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

Android builds additionally require the Android SDK.

## Keeping this guide current

Whenever routes, screen modules, student fields, storage behavior, or test
responsibilities change, update the matching sections and source map in this
file in the same change. Keep `README.md` aligned for user-facing setup
instructions.
