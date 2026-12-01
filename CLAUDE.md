# Hatl3ab (هتلعب)

An offline-first Arabic/English party trivia mobile game (Android & iOS) with Egyptian flavor. Two teams compete on a 6-category × 6-cell board (200 / 400 / 600 × 2 = 36 questions). Questions are **open-ended** (no multiple choice) — the host reveals the answer and judges.

## SDK
- Flutter **3.47.8** (Dart 3.13), at `C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat`. Always use this exact SDK, never the `flutter` on PATH.

## Architecture
Read `docs/ARCHITECTURE.md` before adding code. In short:
- `modules/<feature>/{bloc,repo,models,widgets}`. Follow the game modules (`modules/content`, `modules/game`, `modules/games_store`, `modules/create_game`) as the reference.
- GetIt DI lives in `core/di/di.dart`: core services & repos are lazy singletons; page cubits are factories.
- Routing uses the `Nav` enum (`core/navigation/nav.dart`). Never call `Navigator.push` with a raw widget.
- Repos are interfaces returning `Either<Failure, T>` through `safeCall` (zero Flutter imports), so a server implementation can replace local repos later without touching screens or cubits.
- States use `Generic*State`.
- Every user-facing string goes into both `ar.arb` and `en.arb`, then run `flutter gen-l10n`. Arabic (RTL) is the default; English is LTR. Use Directional widgets only.

## Design & Brand (final)
- Brand tokens live ONLY in `core/theme/tokens/app_colors.dart`, `app_fonts.dart`, `app_dimens.dart`, and `app_breakpoints.dart`. Never hard-code hex values, strings, or magic numbers in widgets.
- State colors (`success` / `error` / `warning`) are placeholder tokens marked `// TODO(design)`.
- Contrast rules: never yellow text on a light background; white text on orange must be bold and large.
- Phones (`shortestSide < 600`): portrait only. Tablets (`shortestSide >= 600`): tablet layout, all orientations allowed.

## Decided v1 Rules (all configurable in `GameConfig`)
- **Screens are offline for now**: local JSON content (`assets/content/content.json`), local persistence via `CacheHelper`, mock offline login (`MockAuthRepo`) gated at "Start game".
- **Supabase layer (ready, not wired to screens yet)**: `AccountRepo`, `CatalogRepo`, `OnlineGamesRepo` through `SupabaseGateway`; see the Supabase section of `docs/ARCHITECTURE.md`. The backend repo is `hatl3ab-BackEnd`.
- **Scoring modes**: `currentTeamOnly` (default) and `anyTeam`. Turn alternates after every resolved question. Manual −/+ adjust (step 100), negative scores allowed.
- **Countdown timer**: per-game choice (`30s / 60s default / 90s / 120s / No limit`), pause/resume, auto-pause during `callFriend`.
- **Helpers**: 4 available (`callFriend`, `twoAnswers`, `benchPlayer`, `bounceBack`), each team picks 3, usable once per game by the current-turn team on the question screen only.
- Never copy Seen Jeem's name, branding, images, helper names, or questions.

## Commands
```powershell
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" pub get
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" gen-l10n
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" analyze
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" test
# Run against Supabase (env/dev.json is git-ignored; copy env/example.json)
& "C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter.bat" run --dart-define-from-file=env/dev.json
```
