import 'package:base_core/base_core.dart';
import 'package:base_voice/base_voice.dart';

import 'pages/game_page.dart';
import 'pages/journal_page.dart';
import 'pages/reset_page.dart';
import 'pages/today_page.dart';

/// Evolve: the one-day reset from Dan Koe's letter (morning excavation,
/// questions through the day, evening synthesis), then the result kept as a
/// game you play every day. A local model asks the harder follow-up question;
/// nothing leaves the device.
final appConfig = BaseAppConfig(
  appId: 'com.showcase.evolve',
  name: 'Evolve',
  wordmark: 'evolve.',
  tagline: 'Spend one day finding the life you refuse and the one you want, then play it like a game. It all stays on this device.',
  welcomeMark: 'one day',
  welcomeDoodle: Doodle.spark,
  // Evolve's own marker colour: sage, for growth (PhoneDots and Burrow are yellow).
  marker: MarkerTint.sage,
  tabs: const [
    BaseTab('today', TodayPage.new),
    BaseTab('reset', ResetPage.new),
    BaseTab('game', GamePage.new),
    BaseTab('journal', JournalPage.new),
  ],
  // Writing is the whole point and works with no model at all, so nothing is
  // required. Where a model is on the device (often because another app of the
  // vendor already downloaded it) the mirror uses it.
  requiredModels: const [],
  optionalModels: [...AppModels.mirror, Dictation.model],
  nativeAi: true,
  ledgerEntries: const [Dictation.ledger, AppLedger.pushes, AppLedger.mirrors, AppLedger.scenes, AppLedger.drafts, AppLedger.quests],
);

abstract final class AppModels {
  /// Gemma 4 E2B: the mirror's questions are worth the size (about 2.6 GB, wants about 6 GB of RAM).
  static const gemma = 'gemma-4-e2b';

  /// Gemma 3 270M: for phones that can't hold E2B. Plainer questions.
  static const small = 'gemma-3-270m';

  /// In order of preference.
  static const mirror = [gemma, small];
}

abstract final class AppLedger {
  static const pushes = LedgerEntry('evolve.pushes', 'asked 1 follow-up question', 'asked %d follow-up questions');
  static const mirrors = LedgerEntry('evolve.mirrors', 'read 1 week back to you', 'read %d weeks back to you');
  static const scenes = LedgerEntry('evolve.scenes', 'wrote your two Tuesdays once', 'wrote your two Tuesdays %d times');
  static const drafts = LedgerEntry('evolve.drafts', 'drafted 1 sentence from your words', 'drafted %d sentences from your words');
  static const quests = LedgerEntry('evolve.quests', 'suggested quests once', 'suggested quests %d times');
}
