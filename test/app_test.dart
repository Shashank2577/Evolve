import 'dart:io';

import 'package:base_core/base_core.dart';
import 'package:base_reminders/base_reminders.dart';
import 'package:evolve/app_config.dart';
import 'package:evolve/data/evolve_data.dart';
import 'package:evolve/data/protocol.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory models;

  late MemoryReminderBackend notifications;
  setUp(() {
    models = Directory.systemTemp.createTempSync('evolve-models-');
    notifications = MemoryReminderBackend();
    EvolveData.remindersFactory = () => Reminders(notifications);
  });
  tearDown(() => models.deleteSync(recursive: true));

  Future<BaseServices> services() => BaseServices.create(
    appConfig,
    store: MemoryJsonStore(),
    modelsRoot: models.path,
    useNativeLocation: false,
    ai: AiRuntime.demo(),
  );

  Future<void> settle(WidgetTester tester, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).first;
    await tester.ensureVisible(f);
    await settle(tester, 3);
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('onboarding, a reset from morning to the game, then a day of play', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    late BaseServices s;
    await tester.runAsync(() async => s = await services());
    await tester.pumpWidget(BaseApp(config: appConfig, services: Future.value(s)));
    await tester.pumpAndSettle();

    expect(find.text('evolve.'), findsOneWidget);
    await tester.tap(find.text("let's start"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('start'));
    await settle(tester);

    // Today, before any reset.
    expect(find.text('one day.'), findsOneWidget);
    expect(find.text('the question for now'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Start: the first morning question opens.
    await tester.tap(find.widgetWithText(InkButton, 'start the reset'));
    await settle(tester);
    expect(find.textContaining('dull and persistent dissatisfaction'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Being tired every afternoon and calling it normal, for years now.');
    await settle(tester, 2);

    // The mirror asks back (the demo engine says it is not a model).
    await tapText(tester, 'ask me back');
    await settle(tester);
    expect(find.textContaining('not a model'), findsOneWidget);

    // No dictation offered where nothing can hear (the demo engine).
    expect(find.text('speak instead'), findsNothing);

    // Dig deeper: one layer down, kept with the answer.
    await tapText(tester, 'dig deeper');
    expect(find.text('layer 1 of 5'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'That nothing would be different anyway.');
    await tester.tap(find.widgetWithText(InkButton, 'go down'));
    await settle(tester);
    expect(find.text('layer 2 of 5'), findsOneWidget);
    await tapText(tester, 'stop here, keep it');
    expect(find.textContaining('Dug 1 of 5 layers'), findsOneWidget);

    // next → the second question, then back out.
    await tester.tap(find.widgetWithText(InkButton, 'next'));
    await settle(tester);
    expect(find.textContaining('three complaints'), findsOneWidget);
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);

    // The reset tab lists it all.
    await tester.tap(find.text('reset').last);
    await settle(tester);
    expect(find.text('copy as reminders'), findsOneWidget);
    expect(find.text('1 of 14 written'), findsOneWidget);
    // Reminders: this phone schedules the six questions a week ahead.
    await tapText(tester, 'remind me');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await settle(tester);
    expect(notifications.scheduled.length, inInclusiveRange(36, 42));
    final data = EvolveData.forServices(s);
    await tester.runAsync(() async {
      await data.answer('eve.refuse', 'I refuse to drift through another year.');
      await data.answer('eve.building', 'A life I chose, built in public.');
      await data.answer('lens.day', 'write 500 words\nwalk 30 minutes');
    });
    await settle(tester);

    // Two Tuesdays from the morning answers.
    await tester.runAsync(() async {
      await data.answer('anti.five', 'I wake up at 7:40 already tired. Meetings until six.');
      await data.answer('vision.tuesday', 'I wake at six and write for two hours before anything else.');
    });
    await tapText(tester, 'two Tuesdays');
    await tester.tap(find.widgetWithText(InkButton, 'write them'));
    await settle(tester);
    expect(find.text('the Tuesday you refuse'), findsOneWidget);
    expect(find.textContaining('7:40'), findsOneWidget);
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);

    // An evening sentence, with drafts from the morning words.
    await tapText(tester, 'what I refuse');
    await tapText(tester, 'drafts from my words');
    expect(find.text('drafts from your words'), findsOneWidget);
    await tapText(tester, 'Meetings until six.');
    expect(find.widgetWithText(TextField, 'Meetings until six.'), findsOneWidget);
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);

    // Build the game from the evening answers.
    await tapText(tester, 'build the game');
    expect(find.text('start playing'), findsOneWidget);
    await tester.tap(find.widgetWithText(InkButton, 'start playing'));
    await settle(tester);
    expect(data.game.quests, ['write 500 words', 'walk 30 minutes']);

    // The game tab shows the board; place yourself on the stages.
    await tester.tap(find.text('game').last);
    await settle(tester);
    expect(data.game.antiVision, 'Meetings until six.', reason: 'the draft tapped in the evening became the stake');
    expect(find.text('Meetings until six.'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    await tester.runAsync(() => data.setPiece(Piece.boss, 'Ship the offer page'));
    await settle(tester);
    await tapText(tester, 'suggest quests');
    await tapText(tester, '60 focused minutes on the boss fight');
    expect(data.game.quests, contains('60 focused minutes on the boss fight'));
    await tapText(tester, 'done');
    await tapText(tester, 'where am I?');
    await tapText(tester, '4. Self-aware');
    expect(data.game.stage, 4);
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);

    // Today: tick a quest, the streak starts.
    await tester.tap(find.text('today').last);
    await settle(tester);
    await tapText(tester, 'write 500 words');
    expect(find.text('1-day streak.'), findsOneWidget);

    // A timeblock on the next quest: the countdown, then tick it off.
    await tapText(tester, 'start a timeblock');
    await tapText(tester, '25 min');
    await tester.tap(find.widgetWithText(InkButton, 'start'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await settle(tester);
    expect(find.text('timeblock'), findsOneWidget);
    expect(find.text('walk 30 minutes'), findsOneWidget);
    expect(notifications.scheduled.values.where((r) => r.payload == 'timer'), hasLength(1));
    await tester.tap(find.widgetWithText(InkButton, 'done, tick it'));
    await settle(tester);
    expect(data.today.done, containsAll(['write 500 words', 'walk 30 minutes']));
    expect(data.timeblock, isNull);

    // Journal: the day is there and the mirror reads the week.
    await tester.tap(find.text('journal').last);
    await settle(tester);
    await tester.tap(find.widgetWithText(InkButton, 'read my week'));
    await settle(tester, 20);
    expect(find.text('the mirror'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Models page lists the mirror's models.
    await tester.tap(find.byTooltip('settings').first);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('models'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('models'));
    await settle(tester);
    expect(find.text('Gemma 4 E2B'), findsWidgets);
  });

  testWidgets('wide: the nav words are a rail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BaseServices s;
    await tester.runAsync(() async {
      s = await services();
      await s.settings.update((x) => x.onboarded = true);
    });
    await tester.pumpWidget(BaseApp(config: appConfig, services: Future.value(s)));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(HandNav)).width, SpaceTokens.railWidth);
    await tester.tap(find.text('reset'));
    await settle(tester);
    expect(find.text('copy as reminders'), findsOneWidget);
  });
}
