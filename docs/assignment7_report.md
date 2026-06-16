# Assignment 7: Local Database and Firebase Cloud

## Purpose

Assignment 7 extends the UFC App with Chapter 15 and Chapter 16 concepts from Flutter Apprentice:

- Chapter 15: local database persistence with SQLite/Drift.
- Chapter 16: Firebase Authentication and Cloud Firestore real-time features.

The implementation keeps the existing project architecture: repository + controller + Provider + screen. Riverpod was not added because the project already uses Provider and ChangeNotifier consistently.

## Chapter 15: Local Database With Drift

Complex saved user data was moved from simple SharedPreferences storage into a structured Drift database.

Implemented files:

- `lib/data/local/ufc_database.dart`
- `lib/data/local/ufc_database.g.dart`
- `lib/data/local/local_saved_repository.dart`
- `lib/data/models/local_saved_models.dart`
- `lib/state/saved_items_controller.dart`

Local tables:

- `saved_reminder_rows`
- `favorite_item_rows`
- `search_history_entry_rows`
- `offline_cached_item_rows`

Visible app behavior:

- Event reminders are saved locally in SQLite.
- Favorite events, athletes, and news articles are saved locally.
- Search history is stored locally through Drift.
- The Saved screen now has tabs for Reminders, Favorites, Searches, and Offline Cache.

## Chapter 16: Firebase Auth and Firestore

Firebase was added as the cloud layer for authenticated fan features and real-time data.

Implemented files:

- `lib/data/remote/firebase_auth_repository.dart`
- `lib/data/remote/firestore_chat_repository.dart`
- `lib/data/remote/firestore_favorites_repository.dart`
- `lib/state/auth_controller.dart`
- `lib/state/chat_controller.dart`
- `lib/state/cloud_favorites_controller.dart`
- `lib/features/auth/auth_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/features/chat/chat_screen.dart`

Firebase routes:

- `/auth`
- `/profile`
- `/chat`
- `/events/:eventSlug/chat`

Firestore collections:

- `fan_messages`
- `event_threads/{eventSlug}/messages`
- `users/{uid}/favorites`

Visible app behavior:

- The Auth screen supports email/password sign in and registration.
- The Profile screen displays the authenticated cloud user.
- Global Fan Chat reads/writes messages through Firestore streams.
- Event Live Chat uses a separate Firestore thread per event.
- If the user is signed in, saved favorites are also synced to Firestore.

## Firebase Configuration Note

Firebase packages and repository code are integrated and configured for the Firebase project:

```text
ufc-app-assignment7
```

Generated config files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

To reconfigure the project later:

```text
flutterfire configure
```

The app also supports Firebase configuration through Dart defines. Details are in:

```text
docs/assignment7_firebase_setup.md
```

Until Firebase is configured, the app does not crash. Auth and chat screens show a safe message explaining that Firebase configuration is missing.

## Tests

Assignment 7 adds a Drift-focused test:

- `test/chapter_15_database_test.dart`

Existing stream tests were updated to use an in-memory Drift database so they can run without a real device path provider.

Verified commands:

```text
flutter analyze
flutter test
```
