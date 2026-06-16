# Assignment 7 Firestore Security Rules

These rules are intended for the Firebase console after running `flutterfire configure`.

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /fan_messages/{messageId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.uid == request.auth.uid;
    }

    match /event_threads/{eventSlug}/messages/{messageId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && request.resource.data.uid == request.auth.uid;
    }

    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null
        && request.auth.uid == userId;
    }
  }
}
```

## Data Model

### fan_messages

Global UFC Fan Chat messages.

Fields:

- `uid`
- `email`
- `displayName`
- `text`
- `createdAt`

### event_threads/{eventSlug}/messages

Event-specific live chat messages.

Fields:

- `uid`
- `email`
- `displayName`
- `text`
- `createdAt`

### users/{uid}/favorites

Authenticated cloud favorites synced from the local Drift favorites table.

Fields:

- `itemType`
- `slug`
- `title`
- `subtitle`
- `imageUrl`
- `sourceUrl`
- `createdAt`
- `syncedAt`
