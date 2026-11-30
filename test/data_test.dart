import 'dart:io';

import 'package:base_core/base_core.dart';
import 'package:evolve/app_config.dart';
import 'package:evolve/data/evolve_data.dart';
import 'package:evolve/data/models.dart';
import 'package:evolve/data/protocol.dart';
import 'package:evolve/logic/mirror.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory models;
  setUp(() => models = Directory.systemTemp.createTempSync('evolve-models-'));
  tearDown(() => models.deleteSync(recursive: true));

  Future<BaseServices> services([JsonStore? store]) => BaseServices.create(
    appConfig,
    store: store ?? MemoryJsonStore(),
    modelsRoot: models.path,
    useNativeLocation: false,
    ai: AiRuntime.demo(),
  );

  test('the protocol has the letter\'s 21 written questions and 9 daytime ones', () {
    expect(Protocol.written, hasLength(21));
    expect(Protocol.of(Part.morning), hasLength(14));
    expect(Protocol.of(Part.evening), hasLength(7));
    expect(Protocol.timed, hasLength(6));
    expect(Protocol.interrupts, hasLength(9));
    expect(Protocol.written.map((q) => q.id).toSet(), hasLength(21), reason: 'ids are unique');
    expect(Protocol.dueAt(DateTime(2026, 1, 1, 10, 59)), isNull);
    expect(Protocol.dueAt(DateTime(2026, 1, 1, 13, 30))!.id, 'i.filmed');
    expect(Protocol.nextAfter(DateTime(2026, 1, 1, 13, 30))!.id, 'i.toward');
    expect(Protocol.nextAfter(DateTime(2026, 1, 1, 21, 1)), isNull);
  });

  test('a reset fills the board, closes, and survives a restart', () async {
    final store = MemoryJsonStore();
    var now = DateTime(2026, 1, 5, 8);
    final s = await services(store);
    final data = EvolveData.forServices(s, clock: () => now);
    await data.ready;

    final r = await data.startReset();
    expect(r.nextQuestion!.id, 'pain.tolerate');
    await data.answer('pain.tolerate', 'Being tired every afternoon.');
    expect(r.nextQuestion!.id, 'pain.complaints');
    now = DateTime(2026, 1, 5, 21, 5);
    await data.answer('i.alive', 'Most alive on the walk.');
    expect(data.today.notes['i.alive'], 'Most alive on the walk.', reason: 'daytime answers reach the journal too');
    await data.answer('eve.refuse', 'I refuse to drift.');
    await data.answer('eve.building', 'A body and a business I built.');
    await data.answer('lens.year', 'Ten clients.');
    await data.answer('lens.month', 'Ship the offer page.');
    await data.answer('lens.day', '- write 500 words\n2. walk 30 min\n\n');

    final board = data.draftGame();
    expect(board.antiVision, 'I refuse to drift.');
    expect(board.vision, 'A body and a business I built.');
    expect(board.quests, ['write 500 words', 'walk 30 min']);
    board.set(Piece.rules, 'no work after 8pm', now: now);
    await data.finishReset(board);
    expect(data.reset!.finished, isNotNull);
    expect(data.bossDay, 1);

    // Play two days.
    await data.toggleQuest('write 500 words');
    expect(data.streak, 1);
    now = DateTime(2026, 1, 6, 9);
    expect(data.streak, 1, reason: 'an untouched today does not break it');
    await data.toggleQuest('walk 30 min');
    await data.toggleQuest('write 500 words');
    expect(data.streak, 2);
    expect(data.xp, 3 * EvolveData.xpPerQuest);
    expect(data.bossDay, 2);
    await data.toggleQuest('walk 30 min');
    expect(data.today.done, {'write 500 words'});

    // A fresh start reads it all back from the store.
    final again = EvolveData.forServices(await services(store), clock: () => now);
    await again.ready;
    expect(again.game.rules, ['no work after 8pm']);
    expect(again.reset!.answer('lens.year'), 'Ten clients.');
    expect(again.streak, 2);
    expect(again.days.first.day, '2026-01-06');

    // A new reset keeps the old one.
    await again.startReset();
    expect(again.pastResets, hasLength(1));
    expect(again.reset!.answers, isEmpty);
    expect(again.game.vision, isNotEmpty, reason: 'the game stays until changed');
  });

  test('the mirror asks back and labels itself honestly on the demo engine', () async {
    final s = await services();
    final data = EvolveData.forServices(s);
    await data.ready;
    final m = Mirror(s);
    expect(m.available, isTrue);
    final short = await m.push('q', 'tired');
    expect(short.text, endsWith('?'));
    expect(short.byModel, isFalse);
    expect(short.stamp, contains('not a model'));
    final long = await m.push('q', 'I keep saying I will start the business but every evening I watch videos instead.');
    expect(long.text, endsWith('?'));
    await data.note('i.alive', 'On the run this morning.');
    final week = await m.week(data);
    expect(week.text, contains('On the run this morning.'));
    expect(week.text.trim(), endsWith('?'));
  });

  test('the new mirror tools: dig, two Tuesdays, drafts, quest ideas', () async {
    final s = await services();
    final data = EvolveData.forServices(s);
    await data.ready;
    final m = Mirror(s);
    await data.answer('anti.five', 'I wake up at 7:40 already tired. Meetings until six. Phone until one in the morning.');
    await data.answer('vision.tuesday', 'I wake at six and write for two hours. Then I train, then I work with clients I chose.');

    // Dig: five different layers, the last asks for the sentence underneath.
    final layers = <Dig>[];
    final asked = <String>{};
    for (var i = 0; i < Mirror.digLayers; i++) {
      final r = await m.dig('q', 'answer', layers);
      expect(r.text, endsWith('?'));
      asked.add(r.text);
      layers.add(Dig(r.text, 'reply $i'));
    }
    expect(asked, hasLength(Mirror.digLayers));
    expect(layers.last.question, contains('one sentence'));
    await data.setThread('anti.five', layers);
    expect(data.reset!.threads['anti.five'], hasLength(5));

    final t = await m.tuesdays(data);
    expect(t.refuse, contains('7:40'));
    expect(t.want, contains('write for two hours'));
    expect(t.byModel, isFalse);
    await data.setTuesdays(t);

    final drafts = await m.drafts('eve.refuse', 'q', data);
    expect(drafts, isNotEmpty);
    expect(drafts.every((d) => d.length <= 140), isTrue);
    expect(await m.drafts('eve.enemy', 'q', data), isEmpty, reason: 'nothing written to draft from');

    expect(await m.questIdeas(data.game), isEmpty, reason: 'no boss fight yet');
    await data.setPiece(Piece.boss, 'Ship the offer page');
    final ideas = await m.questIdeas(data.game);
    expect(ideas, hasLength(3));
    await data.addQuest(ideas.first);
    await data.addQuest(ideas.first);
    expect(data.game.quests, [ideas.first], reason: 'no duplicates');

    // All of it survives a restart.
    final again = EvolveData.forServices(await services(s.store));
    await again.ready;
    expect(again.reset!.threads['anti.five']!.last.answer, 'reply 4');
    expect(again.reset!.tuesdays!.want, t.want);
  });

  test('wipe forgets what is in memory', () async {
    final s = await services();
    final data = EvolveData.forServices(s);
    await data.ready;
    await s.settings.update((x) => x.onboarded = true);
    await data.startReset();
    await data.setPiece(Piece.vision, 'x');
    await s.wipe();
    expect(data.reset, isNull);
    expect(data.game.isEmpty, isTrue);
  });
}
