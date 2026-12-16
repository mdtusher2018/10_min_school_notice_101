# Notice 101

A calm, single-screen notice board. Unread notices stand out, tapping a card expands it in place and
marks it read instantly, and a failed save rolls back kindly with a Retry snackbar.

## How to run

This repo contains `lib/`, `assets/`, `test/` and `pubspec.yaml`. Platform folders are not committed, so:

```bash
flutter create . --platforms=android,ios   # once, generates android/ and ios/
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed + riverpod codegen
flutter run
flutter test
flutter analyze && dart format .
```

## Seeing every state (all through the `⋮` menu in the app bar)

| State | How |
|---|---|
| Loading | Open the app. The mock list call takes 5 s and shows skeletons. |
| Empty | Menu → "Empty next load", then pull to refresh. |
| Error | Menu → "Fail next load", then pull to refresh (or relaunch). Tap Retry. |
| Rollback | Menu → "Fail next save", then tap an unread notice. It flips back to unread and a snackbar offers Retry. |
| Caught up | Mark everything read, then choose the Unread chip. |
| Bangla | Menu → বাংলা / English. |

The brief asks for both "turn off the internet" and a debug switch. The data is a local mock, so the
switch is the reliable way to show the error state. Failures are one-shot, as the brief describes.

## Architecture

```
lib/
  core/            theme (+ spacing extension), router, debug flags, mock Dio adapter
  features/notices/
    domain/        Notice (freezed), NoticeFilter, NoticeRepository interface + provider
    data/          NoticeRepositoryImpl (Dio), ReadStore (shared_preferences)
    presentation/  controllers (riverpod codegen), screen, widgets, formatters
```

## Key decisions

- **Screens never import the data layer.** `noticeRepositoryProvider` is declared in `domain` and
  overridden in `main.dart`, the only place that knows the concrete classes.
- **Optimistic update with exact rollback.** `markRead` flips the item immediately, calls the repository,
  and on `NoticeException` flips it back and returns `false`. The screen turns that into a snackbar with
  Retry. No raw error text ever reaches the UI.
- **Double-tap protection** is an in-flight set per id (and a flag for Mark all). A second tap during a
  save is a no-op, and it is unit tested.
- **Persistence only after success.** `ReadStore` is written after the mock server accepts the save, so a
  failed save never leaves a phantom "read" on disk. On start the mock API is seeded from the store.
- **Unread is not colour alone:** bold title, a "New" text pill with a dot, a thicker border, and read cards
  fade to 60% opacity. The count badge in the title counts down immediately.
- **Unread filter keeps the card you just opened visible**, so it doesn't vanish under your finger.
- **Mock JSON uses `age_minutes`** instead of a fixed time of day. The mock API converts it to
  `published_at` on each request, so "2 h ago" and "Yesterday" are always true. Shape otherwise matches the brief.
- **Latency:** list call 5 s (per the States section), writes 0.5 s.
- **Theme:** palette from the brief via `ColorScheme`, spacing through a `ThemeExtension`
  (`context.sp`), light and dark. No hard-coded user text: everything is in `assets/translations`.

## What I cut

- Swipe to mark read/unread with undo.
- Attachment chip opens nothing (it only shows when a notice has a link; no `url_launcher`).
- Widget/golden tests; only controller unit tests are included.

## With more time

- Real connectivity detection and offline caching of the list.
- Swipe actions with undo, and animated list reordering.
- Golden tests for all screens in light, dark, English and Bangla.
- Accessibility pass with TalkBack/VoiceOver and larger text scales.

## Verification status (please read)

This code was written without a Flutter SDK available, so **`flutter analyze`, codegen and the tests have not
been run by me**. Run the commands above first; if the analyzer reports anything, it should be small.
Screenshots and the 30-second recording also need to be captured on a device or emulator.

## AI usage log

See [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md).
