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

The demo has working navigation, searchable module lists, a student register
with edit, confirmed delete, and class promotion actions, attendance toggles,
fee status actions, and assistant queries. Promotion follows Kachi through Ten,
then moves students into Alumni. On Android, student admission details and
attendance use Cloud Firestore. iOS continues to use app-private SQLite, and
web continues to use in-memory sample data. Other school modules remain
demonstration workflows and are not yet persisted.

The Android app is configured for Firebase project
`gen-lang-client-0743848493`; its Firestore database is in `asia-south1`
(Mumbai). Android has a separate Firebase Email/Password admin sign-in; the
`admin` / `admin` demo login does not authenticate to Firebase. Create the
admin account in Firebase Authentication, then create an `admins` document
whose document ID is that user's Firebase UID. Deploy the checked-in
`firestore.rules` with:

```bash
firebase deploy --only firestore:rules
```

Only allowlisted admins can read, write, or delete student records. Rules must
be deployed and the admin UID document configured before cloud CRUD will work.
Do not use public rules or store real student records before the admin account
and rules are configured. To configure a different Firebase project, install
the FlutterFire CLI and run:

```bash
flutterfire configure --project=YOUR_PROJECT_ID --platforms=android
```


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

The Android app requests no runtime permissions. Student and attendance
records are sent to Cloud Firestore over the network.

## Production requirements

This project is currently a UI prototype with sample data, not a production
school ERP. Android Cloud Firestore and iOS SQLite currently cover student
records and student attendance only. Firebase Authentication is limited to the
Android admin sign-in; there is no staff/student role enforcement, file upload,
print/export service, encrypted backup, or restore implementation. Do not enter
real student or staff data until the admin account and Firestore rules are
configured. Those capabilities require additional security and platform-specific
integrations before deployment.
