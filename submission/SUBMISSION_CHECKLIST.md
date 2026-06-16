# Assignment 7 Submission Checklist

## Chapter 15: Local Database

- Drift dependency added.
- SQLite runtime dependency added.
- `UfcDatabase` created.
- Generated Drift file included: `ufc_database.g.dart`.
- `saved_reminder_rows` table added.
- `favorite_item_rows` table added.
- `search_history_entry_rows` table added.
- `offline_cached_item_rows` table added.
- `LocalSavedRepository` added.
- `SavedItemsController` reads/writes through Drift.
- Saved screen has Reminders tab.
- Saved screen has Favorites tab.
- Saved screen has Searches tab.
- Saved screen has Cache tab.
- Event detail can save reminders and favorite events.
- Athlete detail can save athletes.
- News detail can save articles.
- Search history is persisted through Drift.

## Chapter 16: Firebase Cloud

- Firebase Core dependency added.
- Firebase Auth dependency added.
- Cloud Firestore dependency added.
- `FirebaseAuthRepository` added.
- `FirestoreChatRepository` added.
- `FirestoreFavoritesRepository` added.
- `AuthController` added.
- `ChatController` added.
- `CloudFavoritesController` added.
- `/auth` route added.
- `/profile` route added.
- `/chat` route added.
- `/events/:eventSlug/chat` route added.
- Global Fan Chat screen added.
- Event Live Chat screen added.
- Cloud favorites sync implemented for signed-in users.
- Firestore security rules documented.

## Documents

- `README.md` updated for Assignment 7.
- `docs/assignment7_report.md` included.
- `docs/assignment7_database_model.md` included.
- `docs/assignment7_firebase_setup.md` included.
- `docs/assignment7_firestore_rules.md` included.
- `submission/ASSIGNMENT7_REPORT.md` included.
- `submission/UFC_Assignment7_Report.html` included.
- `submission/UFC_Assignment7_Report.pdf` included.

## Verification

- `flutter analyze` passes.
- `flutter test` passes.
- `flutter build apk --debug` passes.

## Package

- Clean zip builder added: `submission/prepare_assignment7_zip.ps1`.
- Final archive: `submission/ufc_app_assignment7_submission.zip`.
- Build folders are excluded.
- `.dart_tool` is excluded.
- IDE files are excluded.
- Local machine config files are excluded from the zip.
