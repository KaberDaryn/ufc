# UFC App ER Diagram

## Purpose

This ERD represents the data model of the UFC mobile application for Assignment 6.

## Entities

- `APP_USER`: local/app user used for favorites, search history, selected tab, and preferences.
- `WEIGHT_CLASS`: UFC divisions such as Lightweight, Welterweight, Middleweight, Heavyweight, and women divisions.
- `FIGHTER`: UFC athlete profile with personal data, fight record, physical stats, and division reference.
- `VENUE`: arena or location where UFC events happen.
- `UFC_EVENT`: UFC event with date, status, poster, and venue reference.
- `FIGHT`: one bout inside a UFC event, including weight class, result data, and nullable winner reference.
- `FIGHT_PARTICIPANT`: associative entity between `FIGHT` and `FIGHTER`.
- `FAVORITE`: saved fighter or event for a user.
- `SEARCH_HISTORY`: recent user search query.

## Relationships

- `APP_USER` 1-to-many `SEARCH_HISTORY`: one app user can have zero or many search history records.
- `APP_USER` 1-to-many `FAVORITE`: one app user can save zero or many favorites.
- `WEIGHT_CLASS` 1-to-many `FIGHTER`: one weight class can contain zero or many fighters.
- `VENUE` 1-to-many `UFC_EVENT`: one venue can host zero or many UFC events.
- `UFC_EVENT` 1-to-many `FIGHT`: one UFC event can contain one or many fights.
- `WEIGHT_CLASS` 1-to-many `FIGHT`: one weight class can classify zero or many fights.
- `FIGHT` 1-to-many `FIGHT_PARTICIPANT`: one fight has participant records.
- `FIGHTER` 1-to-many `FIGHT_PARTICIPANT`: one fighter can appear in many fight participant records.
- `FIGHTER` 1-to-many `FAVORITE`: one fighter can be referenced by zero or many favorites.
- `UFC_EVENT` 1-to-many `FAVORITE`: one UFC event can be referenced by zero or many favorites.
- `FIGHTER` 1-to-many `FIGHT`: one fighter can be the winner of zero or many fights; one fight may have zero or one winner.

## Many-to-many resolution

The many-to-many relationship between `FIGHT` and `FIGHTER` is resolved through `FIGHT_PARTICIPANT`.
A fighter can participate in many fights, and a fight contains multiple fighters.
`FIGHT_PARTICIPANT` also stores participant-specific data such as corner and result.

## Business Rules

1. One venue can host many UFC events.
2. One UFC event contains many fights.
3. One fight belongs to one UFC event.
4. One fight has exactly two fighters through FIGHT_PARTICIPANT.
5. One fighter can participate in many fights.
6. One fighter belongs to one weight class.
7. One user can save many favorite fighters or events.
8. One user can have many search history records.
9. Upcoming fights may not have a winner yet.
10. Completed fights must have result information.

## Files

- `docs/ufc_app_erd.mmd`: editable Mermaid source.
- `docs/ufc_app_erd.svg`: formal Crow's Foot ERD visual export.
- `docs/ufc_app_erd.png`: PNG export for Moodle.
- `docs/ufc_app_erd.md`: explanation for defence.
