# UFC App Assignment 7 Submission

This folder contains the hand-in package for Cross-platform Mobile Development - Assignment 7.

## Included

- `ASSIGNMENT7_REPORT.md`
- `UFC_Assignment7_Report.html`
- `UFC_Assignment7_Report.pdf`
- `SUBMISSION_CHECKLIST.md`
- final zip archive: `ufc_app_assignment7_submission.zip`
- Assignment 7 docs inside the project zip:
- `docs/assignment7_report.md`
- `docs/assignment7_database_model.md`
- `docs/assignment7_firebase_setup.md`
- `docs/assignment7_firestore_rules.md`

## Assignment 7 Focus

- Chapter 15: Local Database with Drift/SQLite
- Chapter 16: Firebase Auth and Cloud Firestore

## Chapter 15 Implementation

The project now stores structured saved data in SQLite through Drift:

- reminders
- favorites
- search history
- offline cache records

The UI proof is the Saved screen with four tabs: Reminders, Favorites, Searches, and Cache.

## Chapter 16 Implementation

The project adds Firebase cloud features:

- email/password auth screen
- cloud profile screen
- global Fan Chat
- event-specific Live Chat
- Firestore cloud favorites sync
- documented Firestore security rules

Firebase requires project configuration before live cloud runtime:

```text
ufc-app-assignment7
```

Firebase has been configured through FlutterFire CLI. The generated files are included in the project zip.

Firebase can also be reconfigured with Dart defines or `flutterfire configure`. See `docs/assignment7_firebase_setup.md` inside the project zip.

## Verification

Verified:

```text
flutter analyze
flutter test
flutter build apk --debug
```
