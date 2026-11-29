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
      if (d.questCount > 0) notes.writeln('- did ${d.done.length} of ${d.questCount} daily quests${d.done.isEmpty ? '' : ': ${d.done.join('; ')}'}');
    }
    final g = data.game;
    final prompt = 'What they want (vision): ${g.vision.isEmpty ? '(not written)' : g.vision}\n'
        'What they refuse (anti-vision): ${g.antiVision.isEmpty ? '(not written)' : g.antiVision}\n'
        'Their one-month project: ${g.boss.isEmpty ? '(not written)' : g.boss}\n\n'
        'Their notes:\n$notes';
    final out = await _complete(mirrorSystem, prompt, maxTokens: 320);
    services.ledger.add(AppLedger.mirrors);
    return MirrorReply(out.trim(), byModel: true, modelName: _name);
  }

  String get _name => services.models.spec(modelId!).name;

  Future<String> _complete(String system, String prompt, {required int maxTokens}) async {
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
          history: [EngineTurn(role: TurnRole.user, text: prompt)],
          sampler: SamplerSettings(temperature: 0.6, topK: 40, topP: 0.9, maxTokens: maxTokens),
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

  static String demoWeek(EvolveData data, List<DayLog> days) {
    if (days.isEmpty) return 'Nothing written in the last 7 days yet. Answer a question from the today page and come back.';
    final done = days.fold(0, (n, d) => n + d.done.length);
    final asked = days.fold(0, (n, d) => n + d.questCount);
    final notes = days.fold(0, (n, d) => n + d.notes.values.where((v) => v.trim().isNotEmpty).length);
    final alive = [for (final d in days) if ((d.notes['i.alive'] ?? '').trim().isNotEmpty) d.notes['i.alive']!.trim()];
    final b = StringBuffer()
      ..writeln('- In ${days.length} ${days.length == 1 ? 'day' : 'days'} you answered $notes ${notes == 1 ? 'question' : 'questions'}.')
      ..writeln(asked == 0 ? '- No daily quests yet.' : '- You did $done of $asked daily quests.');
    if (alive.isNotEmpty) b.writeln('- Most alive, in your words: "${alive.first}"');
    b
      ..writeln()
      ..write(asked > 0 && done * 2 < asked
          ? 'What were you doing instead of the quests, and what did that protect?'
          : 'What would your notes look like if you were already the person in your vision?');
    return b.toString();
  }
}
