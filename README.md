<p align="center"><img src="docs/icon.png" width="112" alt="Evolve icon: hand-drawn rings with an arrow rising out of them"></p>

# evolve.

**Spend one day finding the life you refuse and the one you want, then play it like a game.**

Evolve turns Dan Koe's protocol from [*How to fix your entire life in 1 day*](https://letters.thedankoe.com/p/how-to-fix-your-entire-life-in-1) into an app for your phone. You write every answer yourself. A small AI model that runs **on the phone**, with no account and no cloud, does the things a good friend with a notebook would do: it asks you a harder question back, reads your week back to you, and turns your own words into scenes and drafts. Nothing you write leaves the device.

The questions keep his wording; the app is not affiliated with him.

<p align="center">
  <img src="docs/screens/01-today-start.png" width="200" alt="today, before the reset">
  <img src="docs/screens/04-dig-deeper.png" width="200" alt="dig deeper: five layers under an answer">
  <img src="docs/screens/06-game-rings.png" width="200" alt="the game drawn as rings">
  <img src="docs/screens/08-today-playing.png" width="200" alt="today, playing: quests, streak, XP">
</p>

---

## Contents

- [When to use it](#when-to-use-it)
- [How a reset day goes](#how-a-reset-day-goes)
- [The game you play after](#the-game-you-play-after)
- [Reminders, timeblocks and speaking instead of typing](#reminders-timeblocks-and-speaking-instead-of-typing)
- [What the AI does (and what it never does)](#what-the-ai-does-and-what-it-never-does)
- [A worked example](#a-worked-example)
- [Every screen](#every-screen)
- [Privacy](#privacy)
- [Run it](#run-it)
- [How it is tested, on Android and iOS](#how-it-is-tested-on-android-and-ios)
- [How it is built](#how-it-is-built)

---

## When to use it

The letter's line: *"the best periods of my life always came after a period of getting absolutely fed up with the lack of progress I was making."* Evolve is for that moment, and for the months after it.

| Use it when… | What to do in Evolve |
| --- | --- |
| You are **fed up**: the same three complaints all year, the same Sunday-night feeling | Block a whole day and run the **reset** (morning, through the day, evening) |
| It is **the turn of the year** or a birthday, and you want more than a resolution | Run the reset once a year; old resets are kept, so you can read last year's |
| You know **what** you want but keep **not doing it** | Use **dig deeper** on *"what is the most embarrassing reason you haven't changed?"* and *"what are you protecting?"* |
| You have a vision but it **doesn't move you** | Read **two Tuesdays**: the day you refuse and the day you want, as scenes |
| You have a **goal for the month** but no idea what today looks like | Tap **suggest quests** on the boss fight and keep two or three |
| You **started strong and drifted** | Open **journal → read my week**: what your behaviour (not your words) says you want |
| An ordinary **Tuesday afternoon** | Turn on **remind me**: at 15:15 your phone asks *"Am I moving toward the life I hate or the life I want?"*. Tap it and answer in a line, or **speak instead** |
| It's time to **do the quest**, not think about it | **Start a timeblock** (25, 50 or 90 minutes); the phone tells you when it's up, then tick it off |
| You think better **out loud**, or you're on a walk | **Speak instead** under any answer; it's written down on the phone |

When **not** to use it: when you are in real crisis or deep grief. The letter calls this a tool for *"the dull and persistent dissatisfaction you've learned to live with"*, not for deep suffering. Talk to a person.

---

## How a reset day goes

The letter's three phases of change are **dissonance → uncertainty → discovery**. The reset is built to walk you through them in one day.

```mermaid
flowchart LR
    subgraph M["morning · 15–30 min"]
      P["the pain<br/>4 questions"] --> A["anti-vision<br/>7 questions"] --> V["vision<br/>3 questions"]
    end
    subgraph D["through the day"]
      I1["11:00 avoiding?"] --> I2["13:30 filmed?"] --> I3["15:15 toward?"] --> I4["17:00 pretending?"] --> I5["19:30 protecting?"] --> I6["21:00 alive / dead?"]
    end
    subgraph E["evening"]
      S["why stuck · the enemy"] --> C["two sentences<br/>refuse / building"] --> L["lenses<br/>year · month · tomorrow"]
    end
    M --> D --> E --> G(("the game"))
```

| Part | What you do | What the AI can add |
| --- | --- | --- |
| **Morning**: psychological excavation | 14 questions: what you tolerate, your three complaints, what your behaviour says you want, the five-year and ten-year Tuesday if nothing changes, the identity you'd have to drop, the embarrassing reason, what you're protecting; then the Tuesday you want in three years, *"I am the type of person who…"*, one thing this week | **ask me back** and **dig deeper** under any answer; **two Tuesdays** once you've written both |
| **Through the day**: interrupting autopilot | Six questions at set times plus three for walks. Tap **copy as reminders** and paste them into your phone's reminders or calendar, with the question in each | **ask me back** under any answer |
| **Evening**: synthesising insight | Why you've been stuck, the actual enemy, one sentence you **refuse** to let your life become, one sentence you're **building toward**, and three lenses: one year, one month, tomorrow | **drafts from my words** for the refuse, building and enemy sentences |
| **The game** | Your evening answers fill the board; edit it and **start playing** | **suggest quests** for the boss fight |

---

## The game you play after

Section VII of the letter: *"turn your life into a video game."* The six pieces sit inside each other like a forcefield. In Evolve they're drawn as hand-drawn rings, in ink once written and in pencil while still empty.

```mermaid
flowchart TB
    S["stake · anti-vision<br/>what happens if you lose"] -.kept out by.-> R
    subgraph R["rules · constraints"]
      subgraph Q["quests · daily levers"]
        subgraph B["boss fight · one-month project"]
          subgraph MI["mission · one-year goal"]
            W(("win<br/>vision"))
          end
        end
      end
    end
```

| Piece | In the game | Where it comes from |
| --- | --- | --- |
| **win** | vision: how you win, until the game evolves | evening: *"what you're building toward"* |
| **stake** | anti-vision: what's at stake if you give up | evening: *"what you refuse to let your life become"* |
| **mission** | one-year goal, your one priority | evening: the one-year lens |
| **boss fight** | one-month project: where you gain XP and loot; shows *day N* | evening: the one-month lens |
| **quests** | daily levers you tick off on **today** (+10 XP each, streak) | evening: the daily lens (one per line), or **suggest quests** |
| **rules** | constraints: what you won't sacrifice | you write them |
| **level** | where you place yourself on the nine stages of ego development (impulsive → unitive) | you pick it, honestly |

---

## Reminders, timeblocks and speaking instead of typing

<p align="center">
  <img src="docs/screens/11-remind-me.png" width="200" alt="remind me: the six questions as notifications">
  <img src="docs/screens/12-timeblock.png" width="200" alt="a timeblock counting down">
  <img src="docs/screens/13-speak.png" width="200" alt="speak instead: dictation on the device">
</p>

| | What it does | Where it runs |
| --- | --- | --- |
| **remind me** (reset → through the day) | The six questions arrive as notifications at 11:00, 13:30, 15:15, 17:00, 19:30 and 21:00, every day. Tapping one opens that question. **The phone schedules them itself**: no server, no account, works offline. They're set a week ahead and topped up each time you open Evolve. | Android, iOS, macOS. Elsewhere use **copy as reminders** for your calendar. |
| **timeblocks** (today → start a timeblock) | The letter's *"2–3 actions you can timeblock tomorrow"*. Pick a quest and 25, 50 or 90 minutes, and a hand-drawn countdown runs. The phone reminds you when time is up, even with Evolve closed. **done, tick it** ticks the quest off. Focused minutes show on today and in the journal. | Everywhere (the end reminder on Android, iOS, macOS) |
| **speak instead** (under every answer) | Record your answer, and **Voz**, the shared speech model, writes it down **on the phone**. The recording is deleted as soon as it's written down. It's added to what you typed, so you can mix the two. | Android, iOS, macOS with Voz downloaded (about 470 MB, once for every app). Hidden where nothing can hear, so it never fakes a transcript. |

Notifications on Android are "inexact", so the phone may deliver one a few minutes late to save battery. In exchange, Evolve doesn't need the exact-alarm permission.

---

## What the AI does (and what it never does)

The letter is blunt: *"Do not attempt to outsource this contemplation to AI."* So Evolve's model **never writes your answers**. Everything it does is aimed back at you.

| Feature | Where | What it does |
| --- | --- | --- |
| **ask me back** | under any answer | Reads what you wrote and asks **one** question, under 25 words, a layer deeper: toward what you avoid, protect or left out |
| **dig deeper** | under any reset answer | A five-layer thread. The model asks, you write, and each layer sits further in on the page. The fifth asks for *the one sentence underneath all of it*. Kept with your reset |
| **two Tuesdays** | reset · game | Two short second-person scenes built **only from details you wrote**: the ordinary Tuesday if nothing changes for five years, and the one three years into the life you want |
| **drafts from my words** | evening sentences | Three one-sentence drafts made from your morning answers. Tap one into the box, then rewrite it until it's yours |
| **suggest quests** | game → quests | Three daily actions for your boss fight, each under 8 words and doable in 90 minutes. One tap adds it |
| **read my week** | journal | Reads your last 7 days (answers and quests done) against your vision and anti-vision. Three bullets on what your *behaviour* suggests you want, then one question |

**The models.** All of these run on the phone through the platform's engines (LiteRT-LM): **Gemma 4 E2B** (about 2.6 GB, for phones with about 6 GB of RAM) or **Gemma 3 270M** for smaller phones. Both are optional, and the app works fully without them. **Models are never inside the app download**: every app of the vendor (PhoneDots, Burrow, Evolve) keeps them in one shared folder on the device, so if PhoneDots already downloaded Gemma, Evolve uses that copy and nothing is downloaded again. On Android this works between apps signed with the same key; on iPhone and Mac it needs the App Group, which needs a signed build (the unsigned test builds keep their own copy). A model no app has yet is fetched once, from *settings → models*.

**Where no model runs** (web, Windows, Linux, and the tests) each feature has a **written stand-in** that says so on the page, such as *"Demo: written by Evolve, not a model"*. The stand-ins are fixed probing questions, your own sentences put end to end, or your shortest sentences as drafts. They never pretend to be AI.

---

## A worked example

What a reset might look like. These are illustrative answers, not real data.

**Morning, 1. What I tolerate**
> Being tired every afternoon and calling it normal. Scrolling at night instead of building the thing.

**ask me back** →
> *What part of this did you leave out because it is too embarrassing to write?*

**dig deeper** → layers 1–3:
> ↳ *And under that, what are you afraid would happen?* That nothing would be different anyway, so why try.
>  ↳ *What do you get out of things staying exactly as they are?* Staying tired means nobody expects anything from me.
>   ↳ *Whose voice is that, originally?* …

**two Tuesdays**, built from *"I wake up at 7:40 already tired… Meetings until six. Phone until one"* and *"I wake at six and write for two hours…"*: one scene you'd refuse, one you'd want.

**Evening** (with **drafts from my words**):
- refuse → *"I refuse to wake up at 45 still waiting to start."*
- building → *"A small business I own, a strong body, mornings that are mine."*
- one year → *Ten paying clients from work I published.*
- one month → *Ship the offer page and three essays.* (the boss fight)
- tomorrow → *write 500 words · walk 30 minutes · send one pitch* (the quests)

**Day 1 of play:** tick *write 500 words* → **1-day streak, 10 XP, boss fight day 1**. At 21:00, today asks *"When did I feel most alive today? When did I feel most dead?"* After a week, **read my week**:
> - In 6 days you answered 9 questions.
> - You did 11 of 18 daily quests.
> - Most alive, in your words: "on the walk; most dead in the 3pm meeting."
>
> *What were you doing instead of the quests, and what did that protect?*

---

## Every screen

<table>
<tr>
<td align="center"><img src="docs/screens/01-today-start.png" width="190"><br><b>today</b><br>before the reset</td>
<td align="center"><img src="docs/screens/02-reset.png" width="190"><br><b>reset</b><br>four parts, 21 questions</td>
<td align="center"><img src="docs/screens/03-ask-me-back.png" width="190"><br><b>a question</b><br>with <i>ask me back</i></td>
<td align="center"><img src="docs/screens/04-dig-deeper.png" width="190"><br><b>dig deeper</b><br>layer 3 of 5</td>
</tr>
<tr>
<td align="center"><img src="docs/screens/05-two-tuesdays.png" width="190"><br><b>two Tuesdays</b><br>refuse · want</td>
<td align="center"><img src="docs/screens/06-game-rings.png" width="190"><br><b>the game</b><br>the board as rings</td>
<td align="center"><img src="docs/screens/07-quest-ideas.png" width="190"><br><b>quest ideas</b><br>for the boss fight</td>
<td align="center"><img src="docs/screens/08-today-playing.png" width="190"><br><b>today</b><br>quests, streak, XP</td>
</tr>
<tr>
<td align="center"><img src="docs/screens/09-journal-mirror.png" width="190"><br><b>journal</b><br>read my week</td>
<td align="center"><img src="docs/screens/10-today-dark.png" width="190"><br><b>dark</b><br>settings → light or dark</td>
<td align="center"><img src="docs/screens/11-remind-me.png" width="190"><br><b>remind me</b><br>the six questions</td>
<td align="center"><img src="docs/screens/12-timeblock.png" width="190"><br><b>timeblock</b><br>one quest, a countdown</td>
</tr>
<tr>
<td align="center"><img src="docs/screens/13-speak.png" width="190"><br><b>speak instead</b><br>written down on the phone</td>
<td colspan="3">These are 390-wide renders from the Flutter test renderer with the bundled fonts, in the stand-in mode, so the AI text is labelled <i>Demo</i>. On a phone with Gemma downloaded the same places hold the model's text. Screenshots from the Android emulator and iOS simulator runs are attached to each <a href=".github/workflows/e2e.yml">end-to-end</a> run (artifacts <code>e2e-android</code>, <code>e2e-ios</code>).</td>
</tr>
</table>

Wide screens (tablets, desktop, web) get the nav words as a rail on the left. Settings has light or dark and **handwritten** or **formal** writing.

---

## Privacy

- Everything you write is kept in the app's own storage on the device (`JsonStore`). There's no account, no sync and no analytics.
- Reminders are local notifications the phone schedules itself, with no push server. Dictation is recorded to the app's own folder, written down on the device, then deleted.
- The model runs on the device. The only network traffic is a model download you start, and *padlock → never go online* stops even that.
- The **padlock** page is a ledger of what the app did (e.g. *"asked 12 follow-up questions"*, *"read 2 weeks back to you"*, *"wrote your two Tuesdays once"*) and every byte it ever downloaded.
- *Padlock → wipe everything* deletes it all.

---

## Download

Builds are on the **[Releases page](../../releases)**: Android (`.apk`), iPhone (unsigned `.ipa` to sideload, iOS 18+), Mac (Apple silicon, macOS 14+), Linux, Windows and web, each with a SHA-256. Test builds are pre-releases: the Android APK is signed with the public vendor test key, and the Apple builds are unsigned. The release notes say how to install each one.

Make a new one from *Actions → Release → Run workflow* (a version such as `1.0.0-beta.2`), or push a tag `v1.0.0`. Add the `ANDROID_KEYSTORE_*` secrets to sign Android with your own key (baseApp `signing/README.md`).

---

## Run it

```bash
flutter pub get
flutter run                 # a connected Android phone or iPhone, or -d chrome / linux / macos / windows
flutter analyze && flutter test
```

Real inference runs on **Android, iOS and macOS** (`nativeAi: true`, LiteRT-LM through `base_ai_native`). Download Gemma in *settings → models*. Release APKs are arm64 only; debug builds keep every ABI so they run on emulators. The APK bundles only the on-device engines Evolve uses (LiteRT-LM for Gemma, and Voz for dictation, set in `android/gradle.properties`).

---

## How it is tested, on Android and iOS

| Layer | What | Where it runs |
| --- | --- | --- |
| Unit | the protocol (21 + 9 questions, timings), the reset → game → days data, streaks and XP, saving and reloading, every mirror tool and its stand-in, a week of reminders (topped up on start, refused permission), timeblocks (end reminder, minutes, tick), wipe | `flutter test` (`test/data_test.dart`); the packages' own tests in baseApp (`base_reminders`, `base_voice`) |
| Widget | the whole app at a 390-wide phone: onboarding → reset → ask me back → dig deeper → remind me → two Tuesdays → drafts → build the game → rings → suggest quests → stages → today → timeblock → journal → models; and the wide rail | `flutter test` (`test/app_test.dart`) |
| **End to end** | the **real app on a device**, with real file storage: the on-device AI bridge answers (`deviceProfile`), the phone schedules, lists and cancels real notifications, the microphone plugin is present and records WAV, the shared model store opens, then the full flow (including a timeblock) with screenshots at every step | `integration_test/app_test.dart` via `flutter drive` on an **Android emulator** (API 34, x86_64) and an **iPhone simulator** (newest iOS), in [`.github/workflows/e2e.yml`](.github/workflows/e2e.yml) |
| Release builds | `flutter build apk --release` (arm64) and `flutter build ios --release --no-codesign`, both with the real LiteRT-LM engines linked | same workflow |

Run the end-to-end test yourself:

```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d <device id>
# screenshots land in build/e2e (or $E2E_SHOTS)
```

The end-to-end flow uses the platform's scripted engine for the AI text, so each run is repeatable. Running Gemma itself needs the model file (2.6 GB, or about 300 MB for the 270M) on a real phone. See *Status* below.

---

## How it is built

Evolve is an app of the [baseApp](https://github.com/Shashank2577/baseApp) platform that lives in its own repo:

- `packages/` holds the platform's packages: **base_design** (the hand-drawn design system from Burrow), **base_models** (the shared on-device model store and catalog from PhoneDots), **base_ai** and **base_ai_native** (the engines and the LiteRT-LM bridges from PhoneDots), **base_core** (the shell: onboarding, settings, models, privacy), **base_reminders** (local notifications) and **base_voice** (on-device dictation). They're mirrored from baseApp by `./base sync Evolve`. **Never edit them here**: change them in baseApp, then sync.
- The root `pubspec.yaml` is a pub workspace with those packages, so the app builds without reaching baseApp. `./base check` in baseApp checks this repo too when it's checked out next to it.

```
lib/
  app_config.dart          name, tabs, models (Gemma 4 E2B, Gemma 3 270M), ledger sentences
  data/protocol.dart       the 21 written questions, 9 daytime ones, the 6 game pieces, the 9 stages
  data/models.dart         ResetRun (answers, dig threads, two Tuesdays), Game, DayLog
  data/evolve_data.dart    everything kept, in the app's JsonStore on the device
  logic/mirror.dart        the local model as a mirror: ask back, dig, Tuesdays, drafts, quests, week
  widgets/rings.dart       the game as concentric hand-drawn rings
  widgets/bits.dart        ask me back / dig deeper, drafts, quest ideas, piece editor
  pages/                   today, reset, question, dig, interrupt, tuesdays, focus (timeblocks), game, stages, journal, day, answers
integration_test/          the end-to-end run on a device
test/                      unit and widget tests
```

### Status

- Verified here (Linux): `flutter analyze` is clean, `flutter test` passes, the end-to-end test passes on the Linux desktop build, `./base check` reports 0 errors, and `flutter build web` and `flutter build linux` succeed.
- Android emulator and iOS simulator: see the latest [End to end run](../../actions/workflows/e2e.yml).
- Not verified yet: Gemma's and Voz's own output on a phone (both need their model files on a real device), a notification actually appearing on screen (the device test schedules, lists and cancels real ones, but skips the permission prompt), and a store release (signing, icon).
