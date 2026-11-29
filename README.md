# Evolve

**Spend one day finding the life you refuse and the one you want, then play it like a game.** Everything you write stays on this device; a local model (Gemma, on the phone) only ever asks you a harder question back.

Evolve turns Dan Koe's protocol from [*How to fix your entire life in 1 day*](https://letters.thedankoe.com/p/how-to-fix-your-entire-life-in-1) into an app. The questions keep his wording; the app is not affiliated with him.

## What it does

| Tab | What's there |
| --- | --- |
| **today** | Before the reset: the way in. After it: the daily quests (tick them for XP and a streak), what you win and what's at stake, and *the question for now*: the daytime question for this hour (11:00, 13:30, 15:15, 17:00, 19:30, 21:00). |
| **reset** | The one-day protocol. **Morning** (14 questions: the pain, the anti-vision, the vision), **through the day** (6 timed questions + 3 for walks, with "copy as reminders" for your phone's reminders or calendar), **evening** (7: why you were stuck, the enemy, the two sentences, the year/month/day lenses), then **the game**. |
| **game** | The six pieces on one page: *win* (vision), *stake* (anti-vision), *mission* (1-year goal), *boss fight* (1-month project, with its day count), *quests* (daily levers), *rules* (constraints). Plus your *level*: where you place yourself on the nine stages of ego development. |
| **journal** | Every day you played, the reset read back, and **read my week**: the mirror reads the last 7 days against your vision and says what your behaviour (not your words) suggests you want, ending with one question. |

The evening answers fill the game for you (the "refuse" sentence becomes the stake, "building toward" the win, the lenses the mission, boss fight and quests); you edit before you start playing.

### The local AI, and what it is not for

The letter is plain: *do not outsource this contemplation to AI.* So the model never answers for you. It does two things:

- **ask me back**: under any answer, the model reads what you wrote and asks **one** follow-up question that goes a layer deeper.
- **read my week**: the mirror described above.

It runs on the device through the base platform's engines: **Gemma 4 E2B** (about 2.6 GB, wants about 6 GB of RAM) or **Gemma 3 270M** for smaller phones. Both are *optional*: the app works fully without them, and if another app of the vendor already downloaded one, Evolve uses that copy (the shared model store; no second download). Where no model runs (web, Windows, Linux, tests) a written stand-in asks a fixed question and says so ("Demo: written by Evolve, not a model").

Nothing is uploaded. The privacy page (padlock) lists what the app did ("asked 12 follow-up questions") and every byte it ever downloaded.

## Built on the base platform

Evolve is an app of the [baseApp](https://github.com/Shashank2577/baseApp) platform that lives in its own repo:

- `packages/` holds the platform's packages (**base_design**, **base_models**, **base_ai**, **base_ai_native**, **base_core**), mirrored from baseApp by `./base sync Evolve` (baseApp `platform.yaml → downstream`). **Never edit them here**: change them in baseApp, then sync. The same sync brings `analysis_options.base.yaml` and the vendor's public test signing key (`signing/`).
- The root `pubspec.yaml` is a pub workspace with those packages as members, so the app builds without reaching baseApp.
- `./base check` in baseApp checks this repo too (design rules, shared models, all six platforms, App Group, Android placeholders, signing) when it is checked out next to baseApp.

```
lib/
  app_config.dart        name, tabs, models, ledger sentences
  data/protocol.dart     the 21 written questions, the 9 daytime ones, the 6 game pieces, the 9 stages
  data/models.dart       ResetRun, Game, DayLog
  data/evolve_data.dart  everything kept, in the app's JsonStore on the device
  logic/mirror.dart      the local model as a mirror (follow-up question, week read back)
  pages/                 today, reset, question, interrupt, game, stages, journal, day, answers
test/                    data + mirror, and the whole flow at a 390-wide phone and on a wide screen
```

## Run it

```bash
flutter pub get
flutter run -d chrome      # or linux, macos, windows, an Android or iOS device
flutter analyze && flutter test
```

Real inference runs on Android, iOS and macOS (`nativeAi: true`; LiteRT-LM through `base_ai_native`). Download Gemma from settings → models; with "never go online" on, nothing is fetched.

## Status

Verified here (Linux): `flutter analyze` clean, `flutter test` passing (data, mirror, the full flow at 390 wide, wide layout), `./base check` 0 errors, `flutter build web` succeeds.

Not verified here: Android, iOS and macOS builds, and real Gemma inference on a phone (no device in this environment). The reminders are copied as text for your own reminders or calendar app; Evolve does not schedule notifications itself yet (the platform has no notification package).
