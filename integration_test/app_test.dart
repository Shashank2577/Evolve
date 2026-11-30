// End to end on a real Android emulator / iOS simulator (or a phone):
//   flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d <device>
// Runs in CI by .github/workflows/e2e.yml, which keeps the screenshots.
import 'dart:io';

import 'package:base_core/base_core.dart';
import 'package:evolve/app_config.dart';
import 'package:evolve/data/evolve_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final phone = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  final platform = kIsWeb ? 'web' : Platform.operatingSystem;
  var surface = false;

  Future<void> settle(WidgetTester tester, [int n = 10]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester, 6);
    // Screenshots are an Android and iOS feature of integration_test.
    if (!phone) return;
    if (Platform.isAndroid && !surface) {
      await binding.convertFlutterSurfaceToImage();
      surface = true;
      await settle(tester, 3);
    }
    await binding.takeScreenshot('$platform-$name');
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).first;
    await tester.ensureVisible(f);
    await settle(tester, 3);
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('the on-device AI bridge is linked and answers', (tester) async {
    if (!phone) return;
    final rt = AiRuntime.forPlatform(nativeBridges: true);
    expect(rt.isDemo, isFalse, reason: 'base_ai_native engines on a phone');
    final p = await rt.llm.deviceProfile();
    debugPrint('device profile: ${p.platform} ${p.model} ${p.totalRamMb} MB');
    expect(p.isNative, isTrue);
    expect(p.totalRamMb, greaterThan(0));
  });

  testWidgets('the real stores open: app data and the shared model store', (tester) async {
    final s = await BaseServices.create(appConfig, ai: AiRuntime.demo());
    debugPrint('model store: ${s.models.location.path} (${s.models.location.description})');
    expect(s.models.location.path, isNotEmpty);
    await s.store.write('evolve.e2e', {'ok': true});
    expect(await s.store.read('evolve.e2e'), {'ok': true});
    await s.store.delete('evolve.e2e');
    // The app's models are in the catalog this build carries.
    for (final id in AppModels.mirror) {
      expect(s.models.spec(id).files, isNotEmpty);
    }
  });

  testWidgets('a whole reset, the game, a day of play and the mirror', (tester) async {
    // Real file storage on the device; the scripted engine so the run is the same every time.
    final s = await BaseServices.create(appConfig, ai: AiRuntime.demo());
    await s.wipe(releaseModels: false);
    await tester.pumpWidget(BaseApp(config: appConfig, services: Future.value(s)));
    await settle(tester, 20);

    expect(find.text('evolve.'), findsOneWidget);
    await shot(tester, '00-welcome');
    await tapText(tester, "let's start");
    await tapText(tester, 'start');
    expect(find.text('one day.'), findsOneWidget);
    await shot(tester, '01-today');

    await tester.tap(find.widgetWithText(InkButton, 'start the reset'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Being tired every afternoon and calling it normal. Scrolling at night instead of building the thing.');
    await settle(tester, 3);
    await tapText(tester, 'ask me back');
    expect(find.textContaining('not a model'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await shot(tester, '02-question');

    await tapText(tester, 'dig deeper');
    expect(find.text('layer 1 of 5'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'That nothing would be different anyway, so why try.');
    await tester.tap(find.widgetWithText(InkButton, 'go down'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Staying tired means nobody expects anything from me.');
    await tester.tap(find.widgetWithText(InkButton, 'go down'));
    await settle(tester);
    expect(find.text('layer 3 of 5'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await shot(tester, '03-dig');
    await tapText(tester, 'stop here, keep it');
    await tester.tap(find.widgetWithText(InkButton, 'next'));
    await settle(tester);
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);

    final data = EvolveData.forServices(s);
    await data.answer('anti.five', 'I wake up at 7:40 already tired, in the same flat. Meetings until six. Phone until one.');
    await data.answer('vision.tuesday', 'I wake at six, write for two hours, train, then work with three clients I chose.');
    await data.answer('eve.refuse', 'I refuse to wake up at 45 still waiting to start.');
    await data.answer('eve.building', 'A small business I own, a strong body, mornings that are mine.');
    await data.answer('lens.year', 'Ten paying clients from work I published.');
    await data.answer('lens.month', 'Ship the offer page and three essays.');
    await data.answer('lens.day', 'write 500 words\nwalk 30 minutes\nsend one pitch');
    await data.answer('i.alive', 'Most alive on the walk; most dead in the 3pm meeting.');

    await tapText(tester, 'reset');
    await shot(tester, '04-reset');
    await tapText(tester, 'two Tuesdays');
    await tester.tap(find.widgetWithText(InkButton, 'write them'));
    await settle(tester, 20);
    expect(find.text('the Tuesday you refuse'), findsOneWidget);
    await shot(tester, '05-tuesdays');
    await tester.tap(find.byTooltip('back').first);
    await settle(tester);
    await tapText(tester, 'build the game');
    await tester.tap(find.widgetWithText(InkButton, 'start playing'));
    await settle(tester);
    expect(data.game.quests, hasLength(3));

    await tapText(tester, 'game');
    await shot(tester, '06-game');
    await tapText(tester, 'suggest quests');
    await settle(tester, 10);
    await shot(tester, '07-quest-ideas');
    await tapText(tester, '60 focused minutes on the boss fight');
    await tapText(tester, 'done');
    expect(data.game.quests, hasLength(4));
    await tapText(tester, 'today');
    await tapText(tester, 'write 500 words');
    expect(find.text('1-day streak.'), findsOneWidget);
    await shot(tester, '08-today-playing');

    await tapText(tester, 'journal');
    await tester.tap(find.widgetWithText(InkButton, 'read my week'));
    await settle(tester, 30);
    expect(find.text('the mirror'), findsOneWidget);
    await shot(tester, '09-journal');
    expect(tester.takeException(), isNull);
    await s.wipe(releaseModels: false);
  });
}
