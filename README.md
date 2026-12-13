# TaleemHub School Management Demo

A Flutter school-management interface inspired by the feature list in the
provided product brief. It brings the main school workflows together in one
responsive dashboard and runs on Flutter-supported platforms.

## Modules

- **Dashboard:** enrollment, teacher, attendance, schedule, and event overview.
- **Students:** student register and admission form.
- **Teachers and staff:** staff directory, attendance, and payroll sample data.
- **Attendance:** mark students present or absent.
- **Fees and billing:** sample dues, payment recording, receipts/history concepts,
  arrears, and defaulter summaries.
- **Exams and results:** exam schedules, marks-entry status, grading, roll slips,
  and result-report concepts.
- **Certificates:** leaving, character, testimonial, and transfer certificate
  request previews.
- **Parent portal:** parent records, notices, and academic/fee access concepts.
- **Book bank:** sample stock, class allocation, and issue/return actions.
- **Inventory and assets:** asset register and stock/dead-stock concepts.
- **Expenses:** expense records, categories, and ledger concepts.
- **Reports:** student, attendance, and financial report templates.
- **Settings and backup:** school profile, role-access concepts, and backup /
  restore information.
- **School assistant:** answers basic questions from the included sample
  attendance, student, teacher, and fee records.

The demo has working navigation, searchable module lists, a student admission
form, attendance toggles, fee status actions, and assistant queries. On Android
and iOS, student admission details and attendance are stored in an app-private
SQLite database. The database is not directly visible in the phone's File
Manager and is removed when the app is uninstalled. Other school modules remain
demonstration workflows and are not yet persisted.

## Code layout

`lib/main.dart` contains the named `/login` and `/dashboard` routes. Screen
implementations and their shared UI are split into files under `lib/screens/`.

## Run locally

Install Flutter, then run:

```bash
flutter pub get
flutter run
```

Demo admin sign-in: `admin` / `admin`.

Run the widget tests with:

```bash
flutter test
```

## Build an Android APK with GitHub Actions

Push this project to GitHub. The **Build Android APK** workflow runs on every
push (or can be started manually from the Actions tab). After it succeeds,
download `taleemhub-android-apk` from the run's **Artifacts** section. This
APK uses Flutter's default debug signing for direct device installation; it
is not signed for Play Store publishing.

The Android app requests no runtime permissions: its SQLite data stays in
app-private storage and it does not use device hardware or network access.

## Production requirements

This project is currently a UI prototype with sample data, not a production
school ERP. Local SQLite storage currently covers student records and student
attendance only. It has no real authentication, role enforcement, file uploads,
print/export service, encrypted backup, or restore implementation. The sign-in
credentials and role selector are for the demo only. Do not enter real student
or staff data. Those capabilities require additional security and
platform-specific integrations before deployment.
