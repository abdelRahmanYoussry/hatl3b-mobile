# Hatl3ab: architecture

This is the same architecture and patterns as `drivethrough_flutter`, cleaned up and without business logic.

## Folder layout

```
lib/
├─ main.dart                 # init DI → runApp (SizeConfig + MaterialApp + l10n + Nav)
├─ core/
│  ├─ app/                   # AppBloc (session: current user), UserModel
│  ├─ cache/                 # CacheHelper (SharedPreferences + JSON)
│  ├─ constants/             # cache keys...
│  ├─ di/di.dart             # GetIt: one place for every registration
│  ├─ localization/          # l10n/*.arb (source) → gen/loc.dart (generated)
│  ├─ navigation/            # Nav enum (all routes) + NavObs (route stack)
│  ├─ remote/                # ApiHelper (Dio), ApiConfig (endpoints), Failure, safeCall
│  ├─ repos/                 # cross-feature repos (LangRepo)
│  ├─ theme/                 # tokens/ (colors, fonts, dimens) + extensions/ + app_theme.dart
│  ├─ utils/                 # data_utils, safe_utils, logger, events, states/
│  └─ widgets/               # shared widgets (buttons, loading, errors, dialogs, feedback)
└─ modules/
   └─ <feature>/
      ├─ <feature>_page.dart
      ├─ bloc/               # <feature>_bloc.dart (Cubit) + <feature>_state.dart
      ├─ repo/               # <feature>_repo.dart
      ├─ models/             # immutable models with defensive fromJson
      └─ widgets/<widget>/   # <widget>.dart + <widget>_theme.dart (ThemeExtension)
```

## Data flow

```
Page ──calls──▶ Cubit ──calls──▶ Repo ──calls──▶ ApiHelper (Dio)
  ▲               │                 │                 │ throws Failure
  └──BlocBuilder──┘ emits state     └─ Either<Failure, T> (safeCall)
```

- **ApiHelper** returns the decoded JSON or **throws a `Failure`**: Network, Server, Unauthorized or Unknown. An interceptor adds the token and the `lang` header. A 401 response also fires `UserLoggedOutEvent`.
- **Repo** wraps its body in `safeCall`, so it returns `Either<Failure, T>` and never throws. Repos have no Flutter imports.
- **Cubit** emits loading, calls the repo, then `fold`s the result into a failed or success state.
- **State** has one field per request, typed with `GenericListState<T>`, `GenericDataState<T>` or `GenericState`.
- **Page** reads the state with `BlocBuilder` and shows `LoadingWidget`, `FailureView` or the content.

## Adding a new feature (checklist)

1. Create `modules/<feature>/` with `models/`, `repo/`, `bloc/` and `widgets/`. Copy `modules/categories` as the template.
2. Add the endpoints to `ApiConfig`.
3. Register them in `core/di/di.dart`: the repo with `registerLazySingleton` and the bloc with `registerFactory`.
4. Add a value to the `Nav` enum, and return the page from `getWidget`, wrapped in its `BlocProvider`.
5. Add the strings to **both** `ar.arb` (Arabic, the template) and `ar_Latn.arb` (Franco), then run `flutter gen-l10n`. `en.arb` is kept but not offered; do not add new keys to it.
6. If a widget needs styling, give it an `XTheme` ThemeExtension next to it and register it in `app_theme.dart`.
7. Add a test with a fake `ApiHelper`, following `test/categories_bloc_test.dart`.

## Supabase (backend)

- The backend lives in the `hatl3ab-BackEnd` repo. Its `docs/DATABASE.md` lists the tables, RPCs and error codes.
- Connection settings come from a git-ignored env file. Copy `env/example.json` to `env/dev.json` and fill it in, then run:
  `flutter run --dart-define-from-file=env/dev.json`
- `SupabaseConfig.isConfigured` is false without the env file. Supabase is then not initialized and the app keeps using the local offline repos.
- Only the publishable (anon) key goes in the app. The service_role key never does.
- Status: the Supabase repos are ready and tested but **no screen uses them yet**. Screens still use the offline repos (`AssetContentRepo`, `LocalGamesRepo`, `MockAuthRepo`) until they are rebuilt from the final design; then cubits switch to `AccountRepo`, `CatalogRepo` and `OnlineGamesRepo`.
- On a server-side 401 (expired session), `supabaseCall` fires `UserLoggedOutEvent`, like `ApiHelper`.
- Purchases: `PurchaseRepo` / `StorePurchaseRepo` (`modules/shop/repo`) on `StoreGateway` (`core/remote/store_gateway.dart`, faked in tests). Its plugin wrapper, `InAppPurchaseStoreGateway`, is the only file that imports `in_app_purchase`. The flow for the future shop cubit:
  - call `start()` once after sign-in; it also finishes purchases left open last time
  - get the packages with `CatalogRepo.getPackages()`, then `loadShop(packages)` to add the **store's** prices
  - call `buy(shopPackage)` and listen to `outcomes`. `credited` comes only after the server confirmed the purchase with the store (`verify-purchase`). `willRetry` means the player paid and the purchase is checked again later, so tell them their money is safe.
  - purchases are consumables. The player's user id is sent with every purchase (Android obfuscatedAccountId, iOS appAccountToken), and the server rejects a purchase without it.
  - `GameBalance.paidGames` can be negative after a refund: show `owedGames`, and use `total` / `canStartGame`.
- Game engine (spec v0.3): see the rules in `CLAUDE.md`. For an online game:
  - `OnlineGamesRepo.startGame` → `OnlineGameMapper.toGame` → play with `GameEngine`
  - after every step, `GameSaver.save(game)`: on the device first, then the server. Failures are kept and resent by `syncPending()`, so call it on app start and when the internet comes back.
  - "Continue": `getGame` → `toGame`. The players and the open question come back from the `state` snapshot.
  - load the server numbers with `CatalogRepo.getSettings()` and turn them into a `GameConfig` with `toGameConfig()`.
- Offline game media: `GameMediaRepo` / `LocalGameMediaRepo` (`modules/games_store/repo`) downloads a game's media into `<app support>/game_media/<gameId>/` (signed URLs expire after 24 h). The flow for the future cubit:
  - after `startGame` / `getGame`, call `downloadGameMedia(game)` **without awaiting** and use the returned game when it completes (files that failed keep their URL)
  - when reopening a game offline, call `useDownloadedMedia(game)`
  - when the game finishes, call `deleteGameMedia(id)`
  - `main.dart` calls `deleteOldMedia()` on start (games not used for 7 days)
  - a `MediaSet` value can be an asset path, an `https://` URL or an absolute file path
- `SupabaseGateway` (`core/remote`) is to Supabase what `ApiHelper` is to REST: repos depend on it, and tests use `FakeSupabaseGateway`. Repos wrap their body in `supabaseCall`, which maps Supabase errors to typed `Failure`s (`BackendFailure` carries a `BackendError` code with Arabic and Franco messages).
- `AccountRepo` / `SupabaseAccountRepo` (`core/repos`): sign up, sign in, forgot password (6-digit code), rename, delete account. Sign-up rules live in `AccountRules`.
- `CatalogRepo` / `SupabaseCatalogRepo` (`modules/content/repo`): sections and categories (no question bank; `LocalizedText` holds Arabic and Franco), plays left, the "try it" question (`MediaSet` with signed URLs), store packages and `GameSettings` from `app_settings`.
- `OnlineGamesRepo` / `SupabaseOnlineGamesRepo` (`modules/games_store/repo`): start a game (`StartGameRequest`), reload it, sync progress (`GameProgress` + `CellResult`), "My games" (`GameSummary`) and the balance (`GameBalance`). `OnlineGame` (`modules/game/models`) reuses `TeamSide`, `GameStatus` and `MediaSet`; its media URLs are signed for 24 hours. The local `GamesRepo` stays for offline saves until the screens move over.
- `RoomRepo` / `SupabaseRoomRepo` (`modules/online_room/repo`): online rooms run by their owner (Migrations 0023 and 0024). Lobby (`createRoom`, `updateRoom` with the team names and helpers, `joinRoom(code)` with the 6 digits, `pickTeam`, `getMyRooms` to come back, `heartbeat` every ~10 s, `setMemberTeam`, `swapMembers`, `shuffleTeams`, `leaveRoom`, `startRoom`, `resumeRoom` after a pause, `replayRoom` → `Room`; `continueOffline` → the id of the game, a normal one from then on), play (`getRoomGame`, `pickCell`, `returnToBoard`, `useHelper`, `endCallFriend`, `revealAnswer`, `judge`, `adjustScore`, `finishRoom` → `RoomGame`) and `watch(code)`, the live `RoomSignal`s of the private Realtime channel `room:<code>`.
  - Only the owner's moves are accepted; the other phones show the same screens. Broadcasts carry no data: on every signal except `RoomOffline`, fetch the state. `RoomOnline` comes on every (re)connect, so a broadcast missed while offline is never a problem.
  - `RoomGame` has no question text on the board; `active` (`RoomQuestion`) holds the open question (none for the benched player), its `answer` once revealed, and the timers as the server counted them (`timersAfter` counts on from `receivedAt`). Media URLs are signed for 1 hour, once per path.
  - `RoomCubit` follows one room: `create` / `join` / `comeBack`, then the owner's moves. `RoomState`: `canPickCell`, `canUse(helper)`, `canReveal`, `canReturnToBoard`, `canJudge`, `canReplay` (all false for the other players), `isPaused` (the owner is away), `removed`, `elapsedSeconds`, `callFriendSeconds`. It resubscribes when `room.code` changes. Screens call `sendHeartbeat` when the app comes back to the front. A bad connection never leaves a phone standing still: every request has a limit (`WaitRules`), a fetch that fails or hangs is tried again until it works, a player's phone refetches the game every second heartbeat, and `slow` / `connectionLost` show «النت ضعيف عندك» / «النت فصل عندك». A question whose media links did not come shows its text first (`RoomGame.mediaPending`) and is fetched again. A paused game takes no move until the owner calls `resume`.
- **The game screens know only `GameCubit`** (abstract, `modules/game/bloc`): `LocalGameCubit` plays a game on one phone over the `GameEngine`; `RoomGameCubit` (`modules/online_room/bloc`) turns every `RoomState` into the same `GameState` and sends the owner's moves to the server. `GameState.room` (`RoomSeat`) is set online only; `canAct` is false for everyone but the owner, and the widgets use it to show the same buttons, not working.
- **`RoomPage`** (`Nav.room`) is one route for the whole life of a room. `RoomView.of(state)` picks what it shows (lobby, «رجعت!», «ادخل الجيم», the game, paused, over), and the popups follow the changes. The page owns the `RoomCubit` it is given. `RoomFlow` holds the ways in: `newGame` (the two popups), `comeBack`, `confirmOffline`.
  - Realtime goes through `SupabaseGateway.broadcastChannel` (`RealtimeSignal`), faked in `FakeSupabaseGateway.channels`.
- Integration tests in `test/integration` run against a LOCAL Supabase (`env/local.json` from `npx supabase status`); the read-only catalog test may also use `env/dev.json`:
  `flutter test test/integration --dart-define-from-file=env/local.json`

## Theming rules (design is NOT final)

- Raw colors live **only** in `core/theme/tokens/app_colors.dart`. Widgets use semantic names (`AppColors.primary`, `colorScheme.surface`...) or a ThemeExtension, never hex values.
- Fonts are set in `AppFonts`. They are null until the Figma design ships.
- Sizes follow the 390x844 Figma frame through size_config: `.w`, `.h`, `.sp` and `.s`.
- When the new Figma design lands, update the tokens first, then the theme extensions. Screens should not need changes.

## Language

- **Arabic** (default, RTL) and **Franco** (decided 2026-12-07): Egyptian Arabic in Latin letters with digits (3 = ع, 7 = ح, 2 = ء, 5 = خ, 8 = غ), e.g. "Yalla nel3ab". The home language button toggles Arabic ⇄ Franco. The choice is stored by `LangRepo` (`ar` / `franco`), which is a `ChangeNotifier` that rebuilds MaterialApp.
- Franco is the locale `ar_Latn` (`AppLocales.franco`, file `ar_Latn.arb`). It runs **left to right**, uses the Latin fonts, and Flutter's own widgets use their English texts (`FrancoFallbackDelegate` wraps the Global delegates in `main.dart`). Check `locale.isFranco` / `locale.isArabicScript`, never `languageCode == 'ar'` alone.
- English stays in the code (`en.arb`, `AppLocales.english`) but is not offered for now; `ar.arb` is the template, so English falls back to Arabic for keys it lacks.
- Content has an optional Franco version (backend Migration 0019): `LocalizedText` holds `ar` / `franco` (`pick(franco: …)`), and `MediaSet` holds `text` / `textFranco` (`textFor(franco: …)`). Both fall back to Arabic when the Franco text is empty. Screens pass `Localizations.localeOf(context).isFranco`. There is no English content.
- Use `EdgeInsetsDirectional` and `AlignmentDirectional` everywhere, so RTL works without extra code.

## Not decided yet (do NOT hard-code)

- In-app purchases (`verify-purchase` on the backend is still a placeholder).
- Game rules from spec v0.3 that wait for the design (timer, helpers...). Server numbers come from `GameSettings`.

Decided since: the backend is Supabase, sign-in is email + password (see the Supabase section).

## Differences from drivethrough (intentional cleanups)

| drivethrough | hatl3ab | why |
|---|---|---|
| `http`-based ApiHelper, with Dio only for multipart | A single Dio `ApiHelper` | One HTTP client, plus interceptors |
| Token and lang passed on every call | Added by an interceptor | Less repeated code in repos |
| `Either<String, T>` and two separate `Failure` classes | `Either<Failure, T>` with a sealed `Failure` | Typed errors and localized messages |
| try/catch repeated in every repo | `safeCall` | Less code |
| `LangRepo` and `LocaleProvider` | `LangRepo` only (a ChangeNotifier) | One source of truth |
| `AppBloc()` singleton factory | `di<AppBloc>()` | Everything goes through DI |
| `print` and `debugPrint` | `logger()`, debug builds only | Clean release logs |
