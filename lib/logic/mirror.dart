import 'package:base_core/base_core.dart';

import '../app_config.dart';
import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';

/// What the mirror wrote, and whether a model wrote it.
class MirrorReply {
  const MirrorReply(this.text, {required this.byModel, this.modelName});
  final String text;
  final bool byModel;
  final String? modelName;

  String get stamp => byModel ? 'Written by ${modelName ?? 'the model'} on this device' : 'Demo: written by Evolve, not a model';
}

/// The local model as a mirror, never as the one who answers. The letter is
/// plain that the contemplation is yours ("do not outsource it to AI"), so
/// the model only ever asks a sharper question about what you wrote, or reads
/// your own notes back to you. Everything runs on this device.
class Mirror {
  Mirror(this.services);
  final BaseServices services;
  int _n = 0;

  LlmEngine get _llm => services.ai.llm;

  /// The model to use: the first of the app's models that is on this device.
  /// Null on a real engine with none downloaded.
  String? get modelId {
    for (final id in AppModels.mirror) {
      if (services.models.isReady(id)) return id;
    }
    return services.ai.isDemo ? AppModels.mirror.first : null;
  }

  bool get available => modelId != null;

  static const pushSystem =
      'You help a person think more honestly about their own life. You never answer for them, never give advice, '
      'never praise or reassure. Read the question they were asked and what they wrote. Then ask exactly ONE short '
      'follow-up question, under 25 words, that goes one layer deeper: toward what they avoid, protect, or left out. '
      'Use their own words where you can. Reply with the question only.';

  static const mirrorSystem =
      'You are a mirror, not a coach. You read a person\'s own notes from the last days, and the life they say they '
      'want and refuse. Using only what they wrote, write three short bullet points on what their behaviour (not '
      'their intentions) suggests they actually want, then one question on its own line. Plain and kind, no advice, '
      'no praise, under 120 words.';

  /// One follow-up question about an answer.
  Future<MirrorReply> push(String question, String answer) async {
    if (services.ai.isDemo) return MirrorReply(demoPush(answer), byModel: false);
    final out = await _complete(pushSystem, 'The question: $question\n\nWhat they wrote: $answer', maxTokens: 96);
    services.ledger.add(AppLedger.pushes);
    return MirrorReply(_oneQuestion(out), byModel: true, modelName: _name);
  }

  /// Reads the last week of notes back against the board.
  Future<MirrorReply> week(EvolveData data) async {
    final days = data.lastDays(7);
    if (services.ai.isDemo) return MirrorReply(demoWeek(data, days), byModel: false);
    final notes = StringBuffer();
    for (final d in days) {
      notes.writeln('${d.day}:');
      for (final e in d.notes.entries.where((e) => e.value.trim().isNotEmpty)) {
        notes.writeln('- asked "${data.interruptText(Protocol.interrupt(e.key))}": ${e.value.trim()}');
      }
      if (d.questCount > 0) {
        notes.writeln('- did ${d.done.length} of ${d.questCount} daily quests${d.done.isEmpty ? '' : ': ${d.done.join('; ')}'}');
      }
    }
    final g = data.game;
    final prompt =
        'What they want (vision): ${g.vision.isEmpty ? '(not written)' : g.vision}\n'
        'What they refuse (anti-vision): ${g.antiVision.isEmpty ? '(not written)' : g.antiVision}\n'
        'Their one-month project: ${g.boss.isEmpty ? '(not written)' : g.boss}\n\n'
        'Their notes:\n$notes';
    final out = await _complete(mirrorSystem, prompt, maxTokens: 320);
    services.ledger.add(AppLedger.mirrors);
    return MirrorReply(out.trim(), byModel: true, modelName: _name);
  }

  static const digLayers = 5;

  static const digSystem =
      'You help a person dig below their own answer, one layer at a time, like a patient interviewer. You never answer '
      'for them, never advise, never praise or reassure. Each turn, read everything they have said and ask exactly ONE '
      'short question, under 25 words, that goes one layer deeper than their last reply: toward the fear, the payoff '
      'of staying the same, or the belief underneath. Use their words. Reply with the question only.';

  /// The next layer down: a question about the last thing you wrote.
  Future<MirrorReply> dig(String question, String answer, List<Dig> layers) async {
    final last = layers.length + 1 >= digLayers;
    if (services.ai.isDemo) return MirrorReply(demoDig(layers.length), byModel: false);
    final history = <EngineTurn>[
      EngineTurn(role: TurnRole.user, text: 'The question I was asked: $question\n\nWhat I wrote: $answer'),
      for (final d in layers) ...[EngineTurn(role: TurnRole.model, text: d.question), EngineTurn(role: TurnRole.user, text: d.answer)],
      if (last) const EngineTurn(role: TurnRole.user, text: '(This is the last layer: ask for the one sentence underneath all of it.)'),
    ];
    final out = await _complete(digSystem, '', history: history, maxTokens: 96);
    services.ledger.add(AppLedger.pushes);
    return MirrorReply(_oneQuestion(out), byModel: true, modelName: _name);
  }

  static const tuesdaySystem =
      'You turn a person\'s own notes into one short scene of an ordinary Tuesday, in the second person and present '
      'tense ("You wake up..."), from waking to 10pm. Use ONLY details they wrote; where they gave none, keep it plain. '
      'No advice, no moral, no title, no lists. 90 to 140 words.';

  /// Both Tuesdays as scenes, from the anti-vision and vision answers.
  Future<Tuesdays> tuesdays(EvolveData data) async {
    final refuseNotes = data.answersFor(const ['anti.five', 'pain.tolerate', 'pain.complaints', 'anti.ten']);
    final wantNotes = data.answersFor(const ['vision.tuesday', 'vision.identity', 'vision.week']);
    if (services.ai.isDemo) {
      return Tuesdays(refuse: demoTuesday(refuseNotes, want: false), want: demoTuesday(wantNotes, want: true), byModel: false);
    }
    final refuse = await _complete(
      tuesdaySystem,
      'Nothing in this person\'s life changes for five years. Write that Tuesday.\n\nTheir notes:\n$refuseNotes',
      maxTokens: 320,
      temperature: 0.8,
    );
    final want = await _complete(
      tuesdaySystem,
      'Three years from now this person lives the life they want. Write that Tuesday.\n\nTheir notes:\n$wantNotes',
      maxTokens: 320,
      temperature: 0.8,
    );
    services.ledger.add(AppLedger.scenes);
    return Tuesdays(refuse: refuse.trim(), want: want.trim(), byModel: true, modelName: _name);
  }

  /// Which morning answers each evening sentence is drawn from.
  static const draftSources = {
    'eve.refuse': ['anti.five', 'anti.ten', 'anti.end', 'pain.tolerate'],
    'eve.building': ['vision.tuesday', 'vision.identity', 'vision.week'],
    'eve.enemy': ['pain.behaviour', 'anti.embarrassing', 'anti.protect', 'anti.identity', 'eve.stuck'],
  };

  static const draftSystem =
      'You help a person compress their own notes into one sentence. Offer three different drafts, each a single '
      'sentence under 25 words, in the first person, built from their own words and images. They will rewrite it; '
      'do not polish it into a slogan. One draft per line, no numbering, nothing else.';

  /// Three one-sentence drafts for an evening question, from your morning answers.
  Future<List<String>> drafts(String questionId, String question, EvolveData data) async {
    final notes = data.answersFor(draftSources[questionId] ?? const []);
    if (notes.isEmpty) return const [];
    if (services.ai.isDemo) return demoDrafts(notes);
    final out = await _complete(draftSystem, 'The sentence to write: $question\n\nTheir notes:\n$notes', maxTokens: 160, temperature: 0.8);
    services.ledger.add(AppLedger.drafts);
    return _lines(out).take(3).toList();
  }

  static const questSystem =
      'You suggest daily actions for a person\'s one-month project. Three actions, each under 8 words, that the person '
      'they are becoming would simply do today, each doable in under 90 minutes and easy to tick off. Lowercase, no '
      'numbering, one per line, nothing else.';

  /// Three daily quests for the boss fight.
  Future<List<String>> questIdeas(Game game) async {
    final boss = game.boss.trim();
    if (boss.isEmpty) return const [];
    if (services.ai.isDemo) return demoQuests(game);
    final out = await _complete(
      questSystem,
      'The one-month project: $boss\nThe one-year goal: ${game.mission}\nAlready doing: ${game.quests.join('; ')}',
      maxTokens: 80,
    );
    services.ledger.add(AppLedger.quests);
    return _lines(out).map(Game.cleanLine).where((q) => q.isNotEmpty && !game.quests.contains(q)).take(3).toList();
  }

  static Iterable<String> _lines(String raw) => raw
      .split('\n')
      .map((l) => Game.cleanLine(l).replaceAll(RegExp(r'^["“]|["”]$'), '').trim())
      .where((l) => l.isNotEmpty && !l.endsWith(':'));

  String get _name => services.models.spec(modelId!).name;

  Future<String> _complete(
    String system,
    String prompt, {
    required int maxTokens,
    List<EngineTurn>? history,
    double temperature = 0.6,
  }) async {
    final id = modelId;
    if (id == null) throw StateError('no model on this device yet');
    final spec = services.models.spec(id);
    await KeepAwake.begin('mirror', 'reading your answers', ai: true);
    final session = 'mirror-${_n++}';
    final out = StringBuffer();
    try {
      if (!_llm.isLoaded(id)) await _llm.load(modelId: id, path: services.models.pathOf(id, spec.files.first.name));
      await for (final e in _llm.generate(
        GenerationRequest(
          modelId: id,
          sessionId: session,
          systemPrompt: system,
          history: history ?? [EngineTurn(role: TurnRole.user, text: prompt)],
          sampler: SamplerSettings(temperature: temperature, topK: 40, topP: 0.9, maxTokens: maxTokens),
        ),
      )) {
        if (e is TokenEvent) out.write(e.text);
        if (e is ErrorEvent) throw StateError(e.message);
      }
    } finally {
      await _llm.resetSession(session);
      await KeepAwake.end('mirror');
    }
    return out.toString();
  }

  /// The first question in a reply, without quotes or a preamble.
  static String _oneQuestion(String raw) {
    var t = raw.trim().replaceAll(RegExp(r'^["“]|["”]$'), '').trim();
    final q = RegExp(r'[^.!?\n]*\?').firstMatch(t);
    if (q != null) t = q.group(0)!.trim();
    return t;
  }

  // ---- written stand-ins where no model runs (web, desktop, tests)

  static const _pushes = [
    'What are you protecting by putting it that way?',
    'If someone watched you instead of listening to you, what would they write here?',
    'What part of this did you leave out because it is too embarrassing to write?',
    'What would it cost you to say this out loud to someone you respect?',
    'Which word in your answer is doing the most hiding?',
    'What would you have to give up if this were completely true?',
    'When did you last decide to change this, and what happened the day after?',
  ];

  /// A fixed probing question, picked by the answer so it is stable.
  static String demoPush(String answer) {
    final words = answer.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words < 12) return 'That is short. What is the sentence you almost wrote next?';
    return _pushes[answer.trim().length % _pushes.length];
  }

  static const _digs = [
    'And under that, what are you afraid would happen?',
    'What do you get out of things staying exactly as they are?',
    'Whose voice is that, originally?',
    'If that belief were wrong, what would you have to do on Monday?',
    'Say it in one sentence: what is underneath all of this?',
  ];

  static String demoDig(int layer) => _digs[layer.clamp(0, _digs.length - 1)];

  static List<String> _sentences(String notes) => [
    for (final line in notes.split('\n'))
      for (final s in line.replaceFirst(RegExp(r'^[^:]{1,40}: '), '').split(RegExp(r'(?<=[.!?])\s+')))
        if (s.trim().length > 12) s.trim(),
  ];

  static String demoTuesday(String notes, {required bool want}) {
    final s = _sentences(notes);
    if (s.isEmpty) return want ? 'Answer "a Tuesday in three years" first.' : 'Answer "five more years" first.';
    return 'In your own words, put end to end:\n\n${s.take(6).join(' ')}';
  }

  static List<String> demoDrafts(String notes) {
    final s = _sentences(notes)..sort((a, b) => a.length.compareTo(b.length));
    return s.where((x) => x.length <= 140).take(3).toList();
  }

  static List<String> demoQuests(Game g) => [
    for (final q in const ['60 focused minutes on the boss fight', 'ship one small piece, however rough', 'read the stake out loud once'])
      if (!g.quests.contains(q)) q,
  ];

  static String demoWeek(EvolveData data, List<DayLog> days) {
    if (days.isEmpty) return 'Nothing written in the last 7 days yet. Answer a question from the today page and come back.';
    final done = days.fold(0, (n, d) => n + d.done.length);
    final asked = days.fold(0, (n, d) => n + d.questCount);
    final notes = days.fold(0, (n, d) => n + d.notes.values.where((v) => v.trim().isNotEmpty).length);
    final alive = [
      for (final d in days)
        if ((d.notes['i.alive'] ?? '').trim().isNotEmpty) d.notes['i.alive']!.trim(),
    ];
    final b = StringBuffer()
      ..writeln('- In ${days.length} ${days.length == 1 ? 'day' : 'days'} you answered $notes ${notes == 1 ? 'question' : 'questions'}.')
      ..writeln(asked == 0 ? '- No daily quests yet.' : '- You did $done of $asked daily quests.');
    if (alive.isNotEmpty) b.writeln('- Most alive, in your words: "${alive.first}"');
    b
      ..writeln()
      ..write(
        asked > 0 && done * 2 < asked
            ? 'What were you doing instead of the quests, and what did that protect?'
            : 'What would your notes look like if you were already the person in your vision?',
      );
    return b.toString();
  }
}
