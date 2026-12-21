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

The app has working navigation, searchable module lists, a student register
with edit, confirmed delete, and class promotion actions, attendance toggles,
fee status actions, and assistant queries. Promotion follows Kachi through Ten,
then moves students into Alumni. Student admission details and attendance are
stored locally using SQLite on Android and iOS. Web and other platforms use
in-memory sample data. Supabase-backed modules read live CSV datasets and store records for fees,
exams, certificates, inventory, and expenses in `sms_app_modules`.

## Code layout

`lib/main.dart` contains the named `/login` and `/dashboard` routes. Screen
implementations and their shared UI are split into files under `lib/screens/`.
See [PROJECT_GUIDE.md](./PROJECT_GUIDE.md) for the architecture map and data
flows.

## Run locally

Install Flutter, then run:

```bash
flutter pub get
flutter run
```

The app currently runs with demo data. Sign in as:

- Username: `admin` or `admin@school.edu.pk`
- Password: `admin`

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

The app requests no runtime permissions and does not send student or attendance
records to a cloud service.

## Production requirements

This project is currently a UI prototype with sample data, not a production
school ERP. Local SQLite on Android and iOS covers student records and
attendance only; there is no staff/student role enforcement, file upload,
print/export service, encrypted backup, or restore implementation. Those
capabilities require additional security and platform-specific integrations
before deployment.
