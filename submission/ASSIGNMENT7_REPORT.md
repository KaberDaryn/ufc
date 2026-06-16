# Assignment 7 Submission Report

## Summary

The UFC App was extended for Assignment 7 with a local-first database layer and Firebase cloud features.

## Chapter 15: Local Database

Implemented Drift/SQLite persistence for structured saved data:

- event reminders
- favorite events, athletes, and news articles
- search history
- offline cached JSON records

The Saved screen now has four tabs:

- Reminders
- Favorites
- Searches
- Cache

## Chapter 16: Firebase Cloud

Implemented Firebase-oriented cloud features:

- Firebase Auth repository and controller
- Auth screen for email/password login and registration
- Profile screen for cloud user information
- Firestore global Fan Chat
- Firestore event-specific Live Chat
- Firestore cloud favorites under `users/{uid}/favorites`
- Firestore security rules document

Firebase is configured for:

```text
ufc-app-assignment7
```

Generated config files are included in the project. If the project is moved to another Firebase account, run `flutterfire configure` again.

## Architecture

The project keeps the existing Provider + ChangeNotifier pattern:

```text
Screen -> Controller -> Repository -> Drift/Firebase
```

This avoids mixing Riverpod into a project that already uses Provider consistently.

## Verification

Verified:

```text
flutter analyze
flutter test
```
