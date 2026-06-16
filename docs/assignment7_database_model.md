# Assignment 7 Drift Database Model

## Local Database

The UFC App uses Drift on top of SQLite for Chapter 15 local persistence.

Database file:

```text
ufc_app.sqlite
```

Main source files:

```text
lib/data/local/ufc_database.dart
lib/data/local/local_saved_repository.dart
lib/state/saved_items_controller.dart
```

## Tables

### saved_reminder_rows

Stores local event reminders.

Fields:

- `id`
- `event_slug`
- `event_title`
- `reminder_type`
- `watch_mode`
- `notification_window`
- `remind_at`
- `source_url`
- `created_at`
- `updated_at`

### favorite_item_rows

Stores locally saved app content.

Fields:

- `id`
- `item_type`
- `slug`
- `title`
- `subtitle`
- `image_url`
- `source_url`
- `created_at`

Supported item types:

- `event`
- `athlete`
- `news`
- `media`

### search_history_entry_rows

Stores recent searches in SQLite instead of using only SharedPreferences.

Fields:

- `id`
- `query`
- `type`
- `created_at`

### offline_cached_item_rows

Stores cached JSON payloads for future offline usage.

Fields:

- `id`
- `item_type`
- `slug`
- `payload_json`
- `cached_at`
- `expires_at`

## Why Drift Was Added

SharedPreferences is still useful for simple settings like theme mode and accent color. Drift is used for structured app data because reminders, favorites, search history, and cached content are multi-field records, not simple key-value settings.
