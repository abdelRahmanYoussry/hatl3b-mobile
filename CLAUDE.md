# Hatl3ab (هتلعب)

An offline-first Arabic/Franco party trivia mobile game (Android & iOS) with Egyptian flavor. Two teams compete on a 6-category × 6-cell board (200 / 400 / 600 × 2 = 36 questions). Questions are **open-ended** (no multiple choice) — the host reveals the answer and judges.

## SDK
- Flutter **3.47.8** (Dart 3.13), at `C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat`. Always use this exact SDK, never the `flutter` on PATH.

## Architecture
Read `docs/ARCHITECTURE.md` before adding code. In short:
- `modules/<feature>/{bloc,repo,models,widgets}`. Follow the game modules (`modules/content`, `modules/game`, `modules/games_store`, `modules/create_game`) as the reference.
- GetIt DI lives in `core/di/di.dart`: core services & repos are lazy singletons; page cubits are factories.
- Routing uses the `Nav` enum (`core/navigation/nav.dart`). Never call `Navigator.push` with a raw widget.
- Repos are interfaces returning `Either<Failure, T>` through `safeCall` (zero Flutter imports), so a server implementation can replace local repos later without touching screens or cubits.
- States use `Generic*State`.
- **Languages: Arabic and Franco only** (decided 2026-12-07). Every user-facing string goes into both `ar.arb` (Arabic, the template) and `ar_Latn.arb` (Franco: Egyptian Arabic in Latin letters with digits, e.g. "Yalla nel3ab", 3 = ع, 7 = ح, 2 = ء, 5 = خ, 8 = غ), then run `flutter gen-l10n`. Arabic (RTL) is the default; Franco is LTR with Latin fonts. `en.arb` stays in the code but is not offered: do not add new keys to it. The home button toggles Arabic ⇄ Franco (`LangRepo`). Content (categories, questions) has optional Franco texts that fall back to Arabic: `LocalizedText.pick(franco:)`, `MediaSet.textFor(franco:)`. Use Directional widgets only.

## Design & Brand (final)
- Brand tokens live ONLY in `core/theme/tokens/app_colors.dart`, `app_fonts.dart`, `app_dimens.dart`, and `app_breakpoints.dart`. Never hard-code hex values, strings, or magic numbers in widgets.
- State colors (`success` / `error` / `warning`) are placeholder tokens marked `// TODO(design)`.
- Contrast rules: never yellow text on a light background; white text on orange must be bold and large.
- **Landscape on every device** (applied 2026-12-11; Figma frames are 844x390): `AppBreakpoints.orientations`. Tablets (`shortestSide >= 600`) get the tablet layout (scaled phone design for now). Numbers use Western digits. `SizeConfigInit` takes the frame short side first (390 x 844) because size_config measures the short side as the width. **Full screen** everywhere (2026-12-15): `SystemUiMode.immersiveSticky` in `main.dart` (re-applied on resume) and `shortEdges` cutout mode in the Android styles; the pages draw under a camera notch too, with no padding.
- **Design system in code** (from Figma `02 Design System`): tokens mirror the Figma variables (`AppColors` scales + semantic names, `AppDimens.space*/radius*/button*/icon*`), text styles in `AppTextStyles.of(context)` (Arabic: Baloo Bhaijaan 2 + Tajawal, Franco: Fredoka + Nunito Sans). Shared widgets in `core/widgets`: `AppButton` (primary/secondary/alert/soft, L/M/S, 4px 3D edge that sinks on press via `Pressable3D`), `AppIconButton`, `AppLinkButton`, `AppTextField`, `AppChip`, `AppToggle`, `AppSegmented`, `AppAlertDialog` (`Nav.alert`, icon + destructive + info), toasts (`context.showMessage(tone:)`, top center over every page, icon first), `AppBanner`. Icons are the 3D PNGs as 256px WebP in `assets/icons3d/` via `Icon3d` / `Icon3D` (arrows drawn for Arabic, mirrored in Franco; never recolor, use the -orange/-purple variants).
- **Screens built from Figma (phase 2):** Splash (`SplashPage`, the Figma motion on one controller), Home (`HomeCubit`: carousel from `CatalogRepo.getHomeCategories` with the local content as fallback, unfinished game, balance; `CategoryWheel`, `HomeBanner`), Settings (`SoundRepo` for sounds / music), How to play, Terms / Privacy (`LegalPage`: text in the arb files, sections split by an empty line). Shared: `AppPage` + `AppSurfaceCard` (inner pages), `AppLoader` (3 bouncing dots), `FailureView` («النت فصل!» for network failures), `AccountBuilder` (the Supabase account when registered, else the mock login), `BalancePill`. Figma-coordinate scenes (splash, wheel) are laid out on the frame size and scaled with `FittedBox`, mirrored by hand in Franco.
- **Account screens (phase 3, Figma A0–A9):** `FreeGameGatePage` (A0), `SignUpPage` on `SignUpCubit` (3 steps since 2026-12-12: one «الاسم بالكامل» field, split into first and family name for the server and needing both, with the birthday picked from the day / month / year wheels, never typed; contact with the country picker and the server phone check; password + terms; then the welcome; a taken email found at the last step goes back to step 2), `SignInPage` (A6), `ForgotPasswordPage` on `PasswordResetCubit` (A7–A9: email, code, new password; wrong vs expired code told apart by time, 1 hour). Never reveal whether an email is registered. Shared: `AccountStage` (stage + speech bubble + mascot + form card), `StepProgress`, `PasswordEye`, `CodeInput`, `AppCheckbox`. `AccountFlow.signIn` / `requireAccount` open these when the server account exists, else the old `MockLoginSheet` (dev fallback only). `Nav.push<T>` pushes untyped and checks the result (the app uses a plain `routes` map).
- **Create game (phase 4, Figma S02):** `NewGamePage` on `NewGameCubit` when the server is configured (`Nav.createGame`; else the old `CreateGamePage`, dev fallback only). Step 1 `CategoriesStep` (search, «عشوائي», sections of `CatalogCategoryCard`, «جرّب» opens `TrialQuestionDialog`), step 2 `TeamsStep` (game name defaults to «جيم» + weekday, team names, helpers, `SplitTeamsDialog`), `PickedRail` on both steps. «ابدأ اللعب»: `AccountFlow.requireAccount`, refresh the balance, 0 games → the `OutOfGamesDialog` packages popup (P8; after a purchase the game starts), else `startGame` → board. `CategoryArt` = server image or a 3D fallback icon.
- **Gameplay (phase 5, Figma S03–S06):** `BoardPage` on `GameCubit` (`Nav.board` provides it and calls `load(gameId)`: the local game, or for online games `getGame` for the questions; content in `GameContent`). The cubit runs the 1s ticker (counts up, pauses for call friend and until `actorReady` on acting questions) and saves every step through `GameSaver`. Widgets: `GameTopBar` (scoreboard, ± by one step, helper chips, ambush armed from there), `BoardGrid`, `QuestionView` (card + side: timer, helper tiles, «الإجابة» / «مين ياخد النقط؟»), `QuestionMedia` + `MediaFullscreenPage` (`video_player`), `ActingPanel` (`qr_flutter`, the QR holds the word), `HelperRevealCard` / `CallFriendCard` / `BenchPickerDialog`, `ResultView` (winner or draw, frame-scaled scene). Tests: `test/modules/game/game_test_kit.dart` (`registerGameCubit`, `saveLocalGame`).
- **Phase 7 (QA and the tester build):** sounds through `SoundPlayer` (`core/sound`: `AudioSoundPlayer` over `audioplayers`, `SilentSoundPlayer` in tests; `SoundPlayer.playEffect`), following the «الأصوات» / «الموسيقى» settings: the tap on every `Pressable3D`, `GameSounds` on the board (cell, helper, points / nobody, the timer turning red, win / draw; `MusicMute` keeps the music quiet there), success on a credited payment and a new account. The files go in `assets/sounds/` (names in its README); a missing file is silent, and none exist yet (from the client). `ResultConfetti` (`confetti`) over the winner / draw screen. The question timer turns red after `GameConfig.questionWarnSeconds`. Temporary launcher icon from the logo on purple (Android adaptive + iOS, store copies in `docs/store/`) until the final icon.
- **Shop and My games (phase 6, Figma P1–P9, S07):** `BalancePage` (`Nav.balance`, from the home balance pill: games left, free game or debt, `PurchaseRow` history from `PurchaseRepo.getHistory`, «تم» / «اترجع» only), `PackagesPage` (`Nav.packages`: `PackageCards` with the store's price, «X جنيه» for EGP via `PriceText`, «أوفر» = `ShopPackage.bestValue`, grey bars from `ShopState.catalog` while the store prices load) and `OutOfGamesDialog` (`Nav.outOfGames`, pops true after a purchase), all on `ShopCubit`. `PurchaseOutcomeListener` shows the result through `Nav.alert` (success, failed with «حاول تاني», pending also for `willRetry`, nothing on cancel). `MyGamesPage` (`Nav.myGames`, home «ألعابي») on `MyGamesCubit`: `MyGameRow` (status, `dateLabel`, question reached or winner / draw, the 6 `CategoryArt`, «كمّل» opens the board, «العب تاني» = a new game); `GameSummary` reads `game_categories` and `game_questions(played_at)` in the same select.

## Decided v1 Rules (all configurable in `GameConfig`)
- **Screens are offline for now**: local JSON content (`assets/content/content.json`), local persistence via `CacheHelper`, mock offline login (`MockAuthRepo`) gated at "Start game".
- **Supabase layer (ready, not wired to screens yet)**: `AccountRepo`, `CatalogRepo`, `OnlineGamesRepo`, `RoomRepo` (online rooms over Realtime) through `SupabaseGateway`; `AccountCubit` (app-wide singleton: restore, sign up/in/out, name, delete, phone check) and `PasswordResetCubit` (email → 6-digit code → new password, 60s resend countdown) in `modules/auth/bloc`; `NewGameCubit` (`modules/create_game/bloc`, the new-game form over Supabase: catalog, games left, balance, "try it" preview, `start_game`, saves the game on the device; replaces `CreateGameCubit` with the new design); `ShopCubit` (`modules/shop/bloc`: store-priced packages, balance, one purchase at a time, games only after the server credits); `AccountSession` (DI singleton: on sign-in starts `PurchaseRepo` and `GameSaver.syncPending`, on sign-out stops it); `MyGamesCubit` (`modules/games_store/bloc`: server games merged with the device, opens the newer copy, offline fallback); `RoomCubit` runs one room for the screens (refetch on every live signal, 10s heartbeat, countdowns from the server clock, asks to reveal when due, `canPickCell`/`canAnswer`/`canJudge`); see the Supabase section of `docs/ARCHITECTURE.md`. The backend repo is `hatl3ab-BackEnd`.
- **Game rules follow spec v0.3** (`GameEngine`): team A starts; the turn alternates after every question.
- **Scoring**: the host picks who gets the points, "team A / team B / nobody" (`AwardToTeam` / `NoWinner`). Manual −/+ adjust (step 100), negative scores allowed.
- **Question timer**: counts up from 00:00 (`elapsedSeconds`), never closes the question, and pauses during `callFriend` (60s countdown). It turns red from `questionWarnSeconds` (60s, server key `question_warn_seconds`; use `GameConfig.isQuestionOverTime`). Decided 2026-12-11; it replaces the "10 seconds for the other team" idea.
- **Helpers**: 5 (`callFriend`, `ambush`, `twoAnswers`, `benchPlayer`, `bounceBack`; same ids as the backend). Each team picks 3, and each is usable once per game by the current-turn team. `ambush` is armed on the board before choosing a cell: if that team gets the points, the other team loses the same. The others are used on the question screen. With `bounceBack`, the other team answers and loses the points if wrong.
- **Play again** = a new game (`replay` → new id, `replayOf`), paid online.
- **Online games**: `OnlineGameMapper` turns a server game into a `Game` and back into `GameProgress`; `GameSaver` saves on the device and syncs (retrying with `syncPending`). Server numbers: `GameSettings.toGameConfig()`.
- **Home carousel**: `CatalogRepo.getHomeCategories()` → `HomeCategory` list in server order (the client's picks from the sheet first, then the newest), each with `isNew` for the «جديد» badge. Works signed out.
- **Acting categories**: `CategoryMode.acting` (backend `categories.mode`): every question in the category is a word one player acts out; the QR code shown to the actor holds the question text.
- Never copy Seen Jeem's name, branding, images, helper names, or questions.

## Project status, CI and release
- Where the whole project stands (design, mobile, backend, stores, client questions):
  `../hatl3ab-BackEnd/STATUS.md`, section "إحنا فين دلوقتي". Read it first; update it after each task.
- CI (`.github/workflows/ci.yml`) on every PR and push to `main`: gen-l10n is up to date, every
  key has Franco, `flutter analyze` with zero issues (infos fail too), `flutter test --exclude-tags supabase`, then the
  screen tests again on a small phone (`--dart-define=SMALL_PHONE=true`: 640 x 360 with 24 + 24 of system bars,
  so the design keeps its scale and loses the bars' height as on a real phone; `pumpScreen` in
  `test/modules/home/home_test_kit.dart`), so no screen overflows or gets cut on short phones. State screens
  (empty, failure) shrink to fit with `FittedBox` instead of scrolling.
  Work on a branch, open a PR; the user merges.
- Android package `com.hatl3ab.hatl3ab` is final (Google Play locks it with the first upload).
  Release builds sign with the upload key from `android/key.properties` (git-ignored; see
  `android/key.properties.example`), else the debug key. Never commit the keystore or passwords.
- Google Play: the client's **personal** developer account, so production needs a closed test
  with 12+ testers for 14 days first. In-app products can be created only after an AAB with
  billing is uploaded.
- Supabase: dev project `dtyqroezsxgozmipbbmv` (`env/dev.json`); prod `orasqbkqmkcsabumtjqm`
  (Frankfurt, the client's). Integration tests (tag `supabase`) run only against the LOCAL stack.

## Commands
```powershell
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" pub get
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" gen-l10n
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" analyze
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" test
# Run against Supabase (env/dev.json is git-ignored; copy env/example.json)
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" run --dart-define-from-file=env/dev.json
# Google Play build, pointed at the PROD project (env/prod.json is git-ignored; signed with android/key.properties)
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" build appbundle --release --dart-define-from-file=env/prod.json
```
