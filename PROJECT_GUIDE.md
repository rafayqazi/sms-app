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
- Android is configured for Firebase project
  `gen-lang-client-0743848493` and its Cloud Firestore database in `asia-south1`
  (Mumbai).
- Android student records and attendance use Firestore. iOS uses local SQLite;
  web and other platforms use in-memory sample data.
- Other school modules are mostly demo UI and are not persisted.

## Source map

```text
lib/
  main.dart                       App bootstrap, theme, routes, auth, parts
  firebase_options.dart           FlutterFire-generated Android options
  data/
    school_store.dart             Student model, store contract, persistence
  screens/
    login_screen.dart              Demo and Firebase admin login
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
android/
  app/google-services.json          Firebase Android app configuration
  app/build.gradle.kts              Android and Google Services plugins
  settings.gradle.kts               Gradle plugin versions
firebase.json                       FlutterFire mapping and Firestore rules path
firestore.rules                     Admin-allowlisted Firestore rules
test/
  firebase_login_test.dart           Firebase login callback and compact layout
  school_store_test.dart             Store CRUD and Firestore serialization
  widget_test.dart                   Navigation and demo workflow tests
```

## App startup, login, and navigation

1. `main()` in `lib/main.dart` initializes Firebase on Android using
   `DefaultFirebaseOptions`; other platforms retain their existing storage
   behavior.
2. `SchoolApp` owns a `SchoolStore`, defines `/login` and `/dashboard`, and
   injects the store into `SchoolDashboard`. Tests can inject
   `MemorySchoolStore`.
3. `LoginPage` has two distinct paths:
   - Demo: `admin` / `admin`. This signs out any Firebase user and is only for
     previewing the UI; it cannot access Firestore under the production rules.
   - Firebase admin: email/password through Firebase Authentication. This is
     shown on Android after Firebase initializes. Successful sign-in opens the
     dashboard; logout signs out of Firebase.
4. Only the Admin role is supported. Parent, Student, and Teacher options are
   demo placeholders.

## Student and attendance data flow

`SchoolStore` in `lib/data/school_store.dart` is the persistence boundary.
`createDefaultSchoolStore()` selects:

- `FirestoreSchoolStore` on Android after Firebase initialization.
- `SqliteSchoolStore` on iOS.
- `MemorySchoolStore` on web and other platforms.

The admission flow is:

1. `students_screen.dart` opens `AddStudentDialog` from
   `student_admission_screen.dart`.
2. The form validates the fields and returns a `StudentRecord`.
3. `_addStudent()` in `school_dashboard.dart` creates the display roll number
   and calls `SchoolStore.addStudent()`.
4. On Android, Firestore stores the record in `students`. Its document ID is
   derived from the lowercased, URI-encoded GR number; duplicate GR numbers are
   rejected. Errors are shown in a snackbar.

The Students page displays a horizontally scrollable table with edit, confirmed
delete, and promote actions. Edits keep the GR number fixed because it is the
Firestore document key. Promotion follows Kachi → One → Two → Three → Four →
Five → Six → Seven → Eight → Nine → Ten → Alumni; numeric grades such as
`Grade 8-A` keep their prefix and section suffix. Students moved to Alumni also
receive `studentStatus: Alumni`. CRUD and promotion use the same `SchoolStore`
methods on Firestore, SQLite, and memory stores.

At startup, `_loadSavedStudents()` loads stored students. If the selected store
is empty, the dashboard seeds its built-in sample records. `saveAttendance()`
updates each student's `is_present` and `attendance_updated_at` fields; it is
not a per-day attendance history.

## Firebase setup and security

- The Android application ID is currently `com.example.todo_app`.
- `lib/firebase_options.dart`, `android/app/google-services.json`, and the
  FlutterFire section in `firebase.json` are generated configuration. If the
  Firebase project or Android application ID changes, rerun FlutterFire
  configuration.
- Enable Email/Password in Firebase Authentication and create an admin user in
  the Firebase Console. The app does not create accounts.
- `firestore.rules` permits student reads, creates, updates, and deletes only
  when `admins/{firebaseUid}` exists. It denies client writes to `admins`.
  Create that `admins` document manually in the Firebase Console using the
  admin user's UID as the document ID.
- Deploy the checked-in rules from the repository root with
  `firebase deploy --only firestore:rules`. Never replace them with public
  read/write rules.
- Firebase Authentication credentials and authorization codes must not be
  committed or shared in source code.

## Development and verification

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

Android builds additionally require the Android SDK. Firebase configuration
currently targets Android only; run `flutterfire configure` again before
enabling Firebase Auth or Firestore on iOS, web, or another platform.

## Keeping this guide current

Whenever routes, screen modules, student fields, storage behavior, Firebase
configuration, authentication, Firestore rules, or test responsibilities
change, update the matching sections and source map in this file in the same
change. Keep `README.md` aligned for user-facing setup instructions.
