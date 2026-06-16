# Assignment 7 Firebase Setup

The app is configured for this Firebase project:

```text
ufc-app-assignment7
```

Generated config files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

Use this guide only if Firebase needs to be reconfigured later.

## Option 1: FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
flutterfire configure
flutter run
```

This is the preferred classroom setup when you have access to your Firebase account.

## Option 2: Dart Defines

The app also supports Firebase configuration through Dart defines:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=your_api_key \
  --dart-define=FIREBASE_APP_ID=your_app_id \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your_sender_id \
  --dart-define=FIREBASE_PROJECT_ID=your_project_id \
  --dart-define=FIREBASE_AUTH_DOMAIN=your_project.firebaseapp.com \
  --dart-define=FIREBASE_STORAGE_BUCKET=your_project.appspot.com
```

Required values:

- `FIREBASE_API_KEY`
- `FIREBASE_APP_ID`
- `FIREBASE_MESSAGING_SENDER_ID`
- `FIREBASE_PROJECT_ID`

Optional values:

- `FIREBASE_AUTH_DOMAIN`
- `FIREBASE_STORAGE_BUCKET`
- `FIREBASE_IOS_BUNDLE_ID`
- `FIREBASE_ANDROID_CLIENT_ID`

## Safe Fallback

If Firebase is not configured, the app does not crash. It keeps Drift/SQLite local features working and disables cloud screens with a clear message.
