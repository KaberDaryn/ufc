# UFC App

Flutter course project for Cross-platform Mobile Development.

The app is built as a UFC-style mobile product and now covers the previous course work plus Assignment 8:

- Chapters 1-14: UI, routing, deep links, SharedPreferences, JSON serialization, networking, state management, streams, and ERD.
- Chapter 15: local database persistence.
- Chapter 16: Firebase Authentication and Cloud Firestore real-time features.
- Chapters 20-21: production-style route, interaction, loading, Hero, slide, scale, and Lottie animations.


## Assignment 8 Summary

Assignment 8 adds Chapter 20-21 animation requirements and app release polish.

Main additions:

- Global fade + slide page transitions in `lib/app/router/app_router.dart`.
- `lib/animations/ufc_animations.dart` animation toolkit: Hero wrapper, scale-in, staggered list items, animated buttons, shimmer loading, pulse indicator, red circular loader, real Lottie loader, animated switcher, favorite burst, and animated counter.
- Real Lottie JSON asset at `assets/lottie/ufc_octagon_loader.json`.
- Animation Showcase route: `/animations`, available through Settings → Animation Showcase.
- Updated Android, iOS, and Web app icons using the supplied UFC logo.
- Fixed missing generated model serialization by adding `lib/data/models/content_models.g.dart`.
- Reworked local persistence so the project no longer depends on a missing generated database file.

Visible proof points:

- Tap athlete cards or news cards to see Hero transitions.
- Open Events, Athletes, News, and Event Detail screens to see staggered slide/fade cards.
- Vote in fight predictions to see animated buttons, progress bars, counters, and pulse indicators.
- Open Settings → Animation Showcase to view the dedicated animation demos.

## Assignment 7 Summary

Assignment 7 adds a local-first persistence layer and cloud fan features.

### Chapter 15: Local Database

Implemented as a local persistence layer with in-memory testing support and JSON file persistence for the app runtime.

Main files:

- `lib/data/local/ufc_database.dart`
- `lib/data/local/local_saved_repository.dart`
- `lib/data/models/local_saved_models.dart`
- `lib/state/saved_items_controller.dart`

Local database tables:

- `saved_reminder_rows`
- `favorite_item_rows`
- `search_history_entry_rows`
- `offline_cached_item_rows`

Visible behavior:

- Event reminders are saved locally.
- Favorite events, athletes, and news articles are saved locally.
- Search history is saved locally.
- Saved screen has four tabs: Reminders, Favorites, Searches, and Cache.

### Chapter 16: Firebase Cloud

Implemented with Firebase Auth and Cloud Firestore.

Main files:

- `lib/data/remote/firebase_auth_repository.dart`
- `lib/data/remote/firestore_chat_repository.dart`
- `lib/data/remote/firestore_favorites_repository.dart`
- `lib/state/auth_controller.dart`
- `lib/state/chat_controller.dart`
- `lib/state/cloud_favorites_controller.dart`
- `lib/features/auth/auth_screen.dart`
- `lib/features/profile/profile_screen.dart`
- `lib/features/chat/chat_screen.dart`

Cloud routes:

- `/auth`
- `/profile`
- `/chat`
- `/events/:eventSlug/chat`

Firestore data:

- `fan_messages`
- `event_threads/{eventSlug}/messages`
- `users/{uid}/favorites`

Firebase has been configured for the `ufc-app-assignment7` project through FlutterFire CLI. The generated runtime config is stored in:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

If you need to reconfigure it on another Firebase project, run:

```bash
flutterfire configure
```

The app also supports Firebase values through `--dart-define`; see `docs/assignment7_firebase_setup.md`.

Without Firebase configuration, the app does not crash. It keeps all local features working and shows a safe message on cloud screens.

## Earlier Assignment 6 Features

The app still includes:

- `http.Client` network layer through `UfcApiService`
- `NetworkUfcRepository`
- Provider + ChangeNotifier state controllers
- StreamController + StreamBuilder flows
- Crow's Foot ERD in `docs/ufc_app_erd.*`

## Main Screens

- Home
- Events
- Event Detail
- Athletes
- Athlete Detail
- News
- News Detail
- Rankings
- Watch
- Search
- Saved
- Settings
- Auth
- Profile
- Fan Chat
- Event Live Chat

## Routing

| Route | Purpose |
|---|---|
| `/` | redirects to setup or home |
| `/login` | local fan setup |
| `/home` | home tab |
| `/events` | events tab |
| `/events/:eventSlug` | event detail |
| `/events/:eventSlug/chat` | event live chat |
| `/athletes` | athletes tab |
| `/athletes/:fighterSlug` | athlete detail |
| `/news` | news feed |
| `/news/:slug` | news detail |
| `/rankings` | rankings |
| `/watch` | media/watch hub |
| `/search?query=&type=` | search |
| `/saved` | local saved center |
| `/settings` | app settings |
| `/auth` | Firebase auth |
| `/profile` | cloud profile |
| `/chat` | global fan chat |
| `/animations` | Chapter 20-21 animation showcase |

## Architecture

The project keeps one consistent state-management style:

```text
Screen -> Controller -> Repository -> Local/Firebase/Network
```

State management uses Provider and ChangeNotifier.

## Documents

Assignment 7:

- `docs/assignment7_report.md`
- `docs/assignment7_database_model.md`
- `docs/assignment7_firebase_setup.md`
- `docs/assignment7_firestore_rules.md`
- `submission/ASSIGNMENT7_REPORT.md`

Assignment 6 ERD:

- `docs/ufc_app_erd.mmd`
- `docs/ufc_app_erd.svg`
- `docs/ufc_app_erd.png`
- `docs/ufc_app_erd.pdf`
- `docs/ufc_app_erd.md`

## Verification

Verified commands:

```bash
flutter analyze
flutter test
flutter build apk --debug
```

## Run

```bash
flutter pub get
flutter run
```

For Android debug APK:

```bash
flutter build apk --debug
```

For local Android release artifacts from a non-ASCII Windows path:

```powershell
.\build_android_release.ps1
```

## Submission

Use the Assignment 7 zip:

```text
submission/ufc_app_assignment7_submission.zip
```

Create it with:

```powershell
.\submission\prepare_assignment7_zip.ps1
```
git clone https://github.com/KaberDaryn/ufc.git
cd ufc
flutter pub get
flutter test
flutter run
