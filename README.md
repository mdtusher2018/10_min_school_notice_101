# Notice 101

A calm, single-screen notice board for students. Unread notices stand out, tapping a card expands it
in place and marks it read instantly, and a failed save rolls back kindly with a Retry snackbar.
English and Bangla, light and dark.

Built with Flutter, Riverpod (codegen), go_router, Dio, freezed and easy_localization.
All data is a local mock. There are no real API keys and no real server.

## Getting the code

Please **clone the repository** rather than downloading the ZIP from GitHub. The ZIP is a snapshot of
`main` without the `.git` folder, so it has no commit history.

```bash
git clone <repo-url>
cd 10_min_school_notice_101
git log --oneline      # commit history
```

## Seeing every state

Everything is driven from the `⋮` menu in the app bar. The brief suggests turning the internet off to
see the error state, but the data is a local mock and never touches the network, so a debug switch is
the reliable way to show it. Failures are one-shot, as the brief describes.

| State | How |
|---|---|
| Loading | Open the app, or menu → "Reload (show loading)". The list call takes 5 s and shows skeletons. |
| Empty | Menu → "Reload empty (empty state)". |
| Error + Retry | Menu → "Reload and fail (error state)", wait for the error screen, tap Retry. |
| Rollback | Menu → "Fail next save (once)", then tap an unread notice (or swipe it, or Mark all read). The item flips back to unread and a snackbar offers Retry. |
| Caught up | Mark everything read, then choose the Unread chip. |
| Bangla / English | Menu → বাংলা. |
| Clean slate | Menu → "Reset demo data". Clears saved read state and re-seeds the mock server. |

Each reload action changes Riverpod state, so the providers rebuild from scratch and fetch immediately.
You do not have to wait for "the next API call".

## What is implemented

Must have:
- Notices are fetched through a repository from a mock API (a Dio `HttpClientAdapter` serving the local
  JSON). The list call answers after 5 s, writes after 0.5 s.
- All / Unread filter chips, an unread count badge in the title (counts down immediately), and pull to refresh.
- Tapping a card expands it in place. There is no detail screen. A tap marks it read optimistically.
- Optimistic mark-as-read and Mark all read, both with rollback and a Retry snackbar. Double taps are ignored.
- Read state survives an app restart (`shared_preferences` behind the `LocalStorageService` interface).
- Loading (skeletons), empty, error (with Retry) and "You're all caught up" states.
- English and Bangla with easy_localization. No hard-coded user text (see Localization).

Bonus (all done):
- Category chips: Exams, Classes, General.
- Swipe a card to toggle read/unread, with an Undo snackbar.
- An attachment chip on notices that have a link.

Unread is never colour alone: bold title, a "New" text pill with a dot, a heavier border, and read
cards fade to 60% opacity.

## Architecture

```
lib/
  main.dart / bootstrap.dart / app.dart   startup, safe init (splash, then error + Retry), MaterialApp.router
  core/
    config/      AppConfig (USE_MOCK_API, API_BASE_URL via --dart-define)
    debug/       DebugController (reviewer's remote control) and the mock Dio adapter
    di/          dependency.dart: app-wide providers (the notice repository)
    error/       AppFailure (sealed) + guardFailures()
    l10n/        locale_keys.g.dart (generated translation keys)
    network/     ApiEndpoints, dioProvider
    storage/     LocalStorageService interface (+ shared_preferences and in-memory impls), StorageKeys
    theme/       colours from the brief, AppSpacing ThemeExtension, light and dark
    router.dart  go_router, one route
  features/notices/
    domain/        Notice (freezed), NoticeFilter, NoticeRepository (interface)
    data/          NoticeRepositoryImpl (Dio), ReadStore (persists read ids)
    presentation/  NoticesController (data), NoticeView (UI state), NoticesState, NoticesScreen,
                   widgets (card, skeleton, state view), utils (formatters, l10n_labels)
assets/
  mock/notices.json          12 notices, English + Bangla
  translations/{en,bn}.json  every user-facing string
```

Layering: presentation talks to the `NoticeRepository` interface through its provider and never imports
`data/`. The concrete repository is wired in one place, `core/di/dependency.dart`.

## Key decisions

- **Optimistic update with exact rollback.** `setRead` flips the item at once, calls the repository, and
  on failure flips back only what it changed and returns `false`. The screen turns that into a friendly
  snackbar with Retry. Raw errors never reach the UI.
- **One failure type.** The data layer wraps every call in `guardFailures`, so Dio errors, timeouts, bad
  JSON and storage errors all become an `AppFailure`. Features decide what to do (roll back, show Retry)
  and never inspect `DioException`.
- **Double-tap protection.** A per-id in-flight set, plus a flag for Mark all. A second tap during a save
  is a no-op (unit tested).
- **Persist only after success.** The read ids are written to local storage after the mock server accepts
  the change, so a failed save never leaves a phantom "read" on disk. A storage hiccup after a successful
  save is logged, not thrown, so it cannot undo a save that worked.
- **Local state wins.** On load, the saved read ids override the server's flags once the user has changed
  anything. Before that, the server's flags are used.
- **Two notifiers, split by what changes.** `NoticesController` owns the data (the list, saves, rollback).
  `NoticeView` owns throwaway UI state (the selected chip and the expanded card id). A refresh never has to
  know about chips, and the opened card stays open while the list updates.
- **A plain sealed state machine for the list** (`Loading | Loaded | Failed`) instead of `AsyncValue`.
  Reloads must start from a clean skeleton and must not keep the previous list on screen. The controller
  watches the debug epoch and rebuilds from scratch, and a generation counter ignores late answers from
  an old load.
- **The Unread filter keeps the card you just opened visible**, so it does not vanish under your finger.
- **Mock JSON uses `age_minutes`** instead of a fixed time of day. The mock API turns it into `published_at`
  on every request, so "2 h ago" and "Yesterday" are always true. The rest of the shape matches the brief.
- **The mock API is a Dio adapter.** `AppConfig.useMockApi` decides whether Dio uses it, so a real backend
  is one `--dart-define` away: `--dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=https://...`
- **Colours and spacing from the theme.** The palette goes through `ColorScheme`, spacing through a
  `ThemeExtension` (`context.sp`).

## Localization

All user text lives in `assets/translations/en.json` and `bn.json`, and the code refers to it only through
generated constants, for example `LocaleKeys.notices_markAllRead.tr()`. A typo in a key is a compile error,
not a blank label at runtime.

- Generate after editing the JSON files with the `easy_localization:generate` command above. It is not part
  of `build_runner`, so it is a separate step. The generated file is committed.
- Keys that depend on a value (the filter and category labels) go through a `switch` in
  `presentation/utils/l10n_labels.dart`, and `AppFailure.subtitleKey` returns constants. Adding an enum value
  without a label does not compile.
- Bangla digits are localised for counts and times.
- **One deliberate exception:** the startup error screen ("Couldn't start the app", "Retry") is plain English in
  `bootstrap.dart`. It shows when startup itself failed, before translations exist, so generated keys could not
  work there.
- **Material strings in Bangla need material_ui's own delegates.** The app uses `material_ui`, which has its own
  `MaterialLocalizations` type, so the delegates from `context.localizationDelegates` (they come from
  `flutter_localizations`) don't cover it. `app.dart` therefore adds `...GlobalMaterialLocalizations.delegates`
  from `material_ui`. Without it, switching to Bangla throws "No MaterialLocalizations found" while English
  keeps working. Don't import `flutter_localizations` in the same file without `show`/`hide`, because both
  packages export a `GlobalMaterialLocalizations` and the import becomes ambiguous.
- The generator does not check that a key exists in both languages. Keep `en.json` and `bn.json` in sync by hand.

## Known gaps (honest list)

- **No automatic retry.** A failed request is shown as an error immediately. Retry is manual: the error
  screen button, or the snackbar action after a failed save. See the roadmap for why and how.
- **No certificate pinning.** The default mock adapter has no TLS, so there is nothing to pin yet.
- The debug menu is visible in every build. It should be limited to debug builds or to `useMockApi`.
- The debug controller is heavier than it needs to be (epoch counters and scenario flags). See the roadmap.
- The attachment chip only displays. It does not open the link (no `url_launcher`).
- `?filter=unread` is implemented in the mock API but the app filters on the client, so the app never calls it.
- Naming is not fully consistent: the storage interface is `LocalStorageService`, but its file, implementation
  and provider are still called `key_value_store.dart`, `SharedPrefsKeyValueStore` and `keyValueStoreProvider`.
- Tests cover the controller and the failure mapping. There are no widget or golden tests yet.
- Some sizes in the notice card (icon box, font size) are literals rather than theme tokens.
- Cards do not announce "unread" to screen readers (the count badge does).

## Roadmap: what I would do with more time

The current version keeps the data layer deliberately thin to fit the scope. These are the steps I would take
to make it production-grade, in rough priority order. (Done already: the repository wiring moved to
`core/di`, the storage sits behind an interface, and translation keys are generated.)

1. **`ApiService` instead of calling Dio from the repository.** One class in `core/network` owns the base
   URL, headers, auth, logging and error mapping, and exposes typed `get/post` methods. Repositories depend
   on it, never on `Dio`, so the HTTP library can change in one place. This is also where retry and
   certificate pinning live.
2. **Finish the storage service.** `LocalStorageService` is already the interface features depend on. Next:
   rename the file, implementation and provider to match, add typed accessors per feature, and give secure
   values (tokens) a separate secure-storage implementation.
3. **Data layer: DTOs, mappers and data sources.** Today `NoticeRepositoryImpl` parses JSON straight into
   the domain `Notice`. Add `NoticeDto` (freezed + `fromJson`), a `NoticeMapper` (DTO to domain), and split
   a `NoticeRemoteDataSource` and `NoticeLocalDataSource`, so the repository only combines them. A backend
   field rename then touches the DTO and mapper, not the UI.
4. **Use cases** (`GetNotices`, `MarkNoticeRead`, `MarkAllRead`). Worth it once there is real business logic
   (for example "mark read only after N seconds of visibility"). With the current logic they would be
   one-line pass-throughs, so I skipped them on purpose.
5. **Simplify the debug tooling.** Replace the epoch counters and scenario enum with plain fault flags
   (`failNextLoad`, `emptyNextLoad`, `failNextSave`) read once by the mock adapter, and use `ref.invalidate`
   to reload. Move the mock to `core/mock`, show the menu only when `useMockApi` is true (or in debug builds),
   and move the language toggle out of the debug menu.
6. **Merge the two notifiers into one.** A single controller whose freezed state carries the list, the filter
   and the expanded card (with `visible` and `unreadCount` as getters). The screen then reads one provider.
   Rollback must flip only the affected item, so it never overwrites a filter change or another save.
7. **Freezed for the list state.** `NoticesState` is a hand-written sealed class. Generate it with freezed
   (`const factory NoticesState.loading()`, `.loaded(notices)`, `.failed(failure)`) for `copyWith`,
   equality and exhaustive `switch` without the boilerplate.
8. **`AsyncNotifier` for the list.** It is the idiomatic Riverpod choice. I used a `Notifier` with a manual
   state machine because the demo needs a clean slate on every reload, and `AsyncValue` keeps the previous
   data during a refresh by default. That default is good for pull to refresh. With `AsyncNotifier` I would
   keep the stale list on pull to refresh and use `ref.invalidate` with `skipLoadingOnRefresh: false` only
   for the explicit retry and debug paths.
9. **Automatic retry with backoff**, as an interceptor in `ApiService`:
   - Retry **GET** requests only: 2 to 3 attempts, exponential backoff with jitter (for example 0.5 s, 1 s, 2 s).
   - Only for transient failures: connection errors, timeouts and 502/503/504. Never for 4xx.
   - Do not auto-retry the optimistic writes. The user already sees the new state, and a delayed rollback is
     confusing. Keep the instant rollback plus the manual Retry. If writes ever need it, retry once and
     only when the endpoint is idempotent (marking read is).
   - **Demo caveat:** the debug "fail once" switch is consumed by the first attempt. With auto-retry on,
     the second attempt would succeed and the error state would never show. Disable retry when
     `AppConfig.useMockApi` is true, or make the switch fail every attempt of that request.
10. **Certificate pinning** in `ApiService`, for the real backend only:
    - Pin the server's **public key (SPKI) hash**, not the whole certificate, so routine certificate
      renewals do not break the app. Ship **at least two pins** (current and backup).
    - With Dio on mobile, set a custom `validateCertificate` on `IOHttpClientAdapter` and compare the hash
      there. Enable it in release builds only.
    - Plan the rotation path up front: remote-updatable pins, or an app update window. A bad pin locks every
      user out, which is worse than no pin.
    - It has no effect on Flutter web, and it does not apply to the mock adapter.
    - Pinning raises the bar against man-in-the-middle attacks. It is one layer, not a replacement for
      server-side auth.
11. **Offline cache** for the list, so the last good list shows when the network is down (stale-while-revalidate).
12. **Quality:** a test that checks `en.json` and `bn.json` have the same keys, widget and golden tests
    (light, dark, English, Bangla), an accessibility pass (TalkBack and VoiceOver, large text), and CI
    running analyze, format and tests.

## AI usage log

Every prompt, in order and verbatim, is in [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md). In short: the first
session produced the initial codebase (Prompt 1) and my design review and fixes (Prompts 2 to 6: robust
startup, storage service, central error handling and endpoints, swipe to toggle, reload-based debug states).
The second session (Prompts 7 to 11) was a review against the brief, the long-term roadmap above, and the
translation-key generator. I reviewed and can explain every file.