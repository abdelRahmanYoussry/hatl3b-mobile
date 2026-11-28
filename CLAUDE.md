# Hatl3ab (هتلعب)

A party trivia game for Egypt first. It has a category board with point values, multiple-choice questions and teams. What sets it apart is online rooms: a host creates a room code and friends join with it.

## SDK
- Flutter **3.47.8** (Dart 3.13), at `C:\Users\agrma\Desktop\Algoriza\sdks\3.47.8\flutter\bin\flutter`. Use this SDK for every command, not the `flutter` on PATH.

## Architecture
Read `docs/ARCHITECTURE.md` before adding code. In short:
- `modules/<feature>/{bloc,repo,models,widgets}`. Copy `modules/categories` as the template.
- GetIt DI lives in `core/di/di.dart`: repos are lazy singletons and blocs are factories.
- Routing uses the `Nav` enum (`core/navigation/nav.dart`). Never call `Navigator.push` with a raw widget.
- Repos return `Either<Failure, T>` through `safeCall`. States use `Generic*State`.
- Every string goes into both `en.arb` and `ar.arb`, then run `flutter gen-l10n`. Arabic is the default, so build for RTL with Directional widgets.

## Design is not final
- A new Figma design is coming. Keep colors and fonts in `core/theme/tokens/` only, and never hard-code a hex value in a widget.

## Product decisions still open
- Realtime backend, auth, payments, timer, team sizes and helpers are not decided. Don't invent them in code. Ask first.
- The reference competitor is Seen Jeem. Take only the game genre and mechanics, never its name, look or content.

## Commands
```
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```
