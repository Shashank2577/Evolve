import 'protocol.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

/// One run of the one-day reset. Done once a year, or whenever you are fed up.
class ResetRun {
  ResetRun({
    required this.started,
    Map<String, String>? answers,
    Map<String, String>? pushes,
    Map<String, List<Dig>>? threads,
    this.tuesdays,
    this.finished,
  }) : answers = answers ?? {},
       pushes = pushes ?? {},
       threads = threads ?? {};

  final DateTime started;

  /// Question or interrupt id → what you wrote.
  final Map<String, String> answers;

  /// Question id → the follow-up question the model asked about your answer.
  final Map<String, String> pushes;

  /// Question id → the layers you dug below your answer.
  final Map<String, List<Dig>> threads;

  /// The two Tuesdays the model wrote from your answers, once asked for.
  Tuesdays? tuesdays;
  DateTime? finished;

  String answer(String id) => answers[id]?.trim() ?? '';
  bool answered(String id) => answer(id).isNotEmpty;

  int answeredIn(Part p) => switch (p) {
    Part.day => Protocol.interrupts.where((i) => answered(i.id)).length,
    Part.game => 0,
    _ => Protocol.of(p).where((q) => answered(q.id)).length,
  };

  int totalIn(Part p) => switch (p) {
    Part.day => Protocol.interrupts.length,
    Part.game => Piece.values.length,
    _ => Protocol.of(p).length,
  };

  /// The first written question not answered yet.
  Question? get nextQuestion {
    for (final q in Protocol.written) {
      if (!answered(q.id)) return q;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'started': started.toIso8601String(),
    'answers': answers,
    'pushes': pushes,
    'threads': {
      for (final e in threads.entries) e.key: [for (final d in e.value) d.toJson()],
    },
    'tuesdays': tuesdays?.toJson(),
    'finished': finished?.toIso8601String(),
  };

  factory ResetRun.fromJson(Map j) => ResetRun(
    started: DateTime.parse(j['started'] as String),
    answers: Map<String, String>.from((j['answers'] as Map?) ?? const {}),
    pushes: Map<String, String>.from((j['pushes'] as Map?) ?? const {}),
    threads: {
      for (final e in ((j['threads'] as Map?) ?? const {}).entries)
        e.key as String: [for (final d in (e.value as List)) Dig.fromJson(d as Map)],
    },
    tuesdays: j['tuesdays'] is Map ? Tuesdays.fromJson(j['tuesdays'] as Map) : null,
    finished: j['finished'] == null ? null : DateTime.parse(j['finished'] as String),
  );
}

/// The game board: six pieces you keep on one page and play every day.
class Game {
  Game({
    this.vision = '',
    this.antiVision = '',
    this.mission = '',
    this.boss = '',
    List<String>? quests,
    List<String>? rules,
    this.stage,
    this.bossStarted,
    this.missionStarted,
  }) : quests = quests ?? [],
       rules = rules ?? [];

  String vision;
  String antiVision;
  String mission;
  String boss;
  List<String> quests;
  List<String> rules;

  /// Where you place yourself on the nine stages (1–9), if you have.
  int? stage;
  DateTime? bossStarted;
  DateTime? missionStarted;

  bool get isEmpty => vision.isEmpty && antiVision.isEmpty && mission.isEmpty && boss.isEmpty && quests.isEmpty && rules.isEmpty;

  /// Pieces with something written in them.
  int get filled => Piece.values.where((p) => text(p).trim().isNotEmpty).length;

  String text(Piece p) => switch (p) {
    Piece.vision => vision,
    Piece.antiVision => antiVision,
    Piece.mission => mission,
    Piece.boss => boss,
    Piece.quests => quests.join('\n'),
    Piece.rules => rules.join('\n'),
  };

  void set(Piece p, String value, {DateTime? now}) {
    final v = value.trim();
    final lines = [
      for (final l in v.split('\n'))
        if (cleanLine(l).isNotEmpty) cleanLine(l),
    ];
    switch (p) {
      case Piece.vision:
        vision = v;
      case Piece.antiVision:
        antiVision = v;
      case Piece.mission:
        if (v != mission) missionStarted = v.isEmpty ? null : (now ?? DateTime.now());
        mission = v;
      case Piece.boss:
        if (v != boss) bossStarted = v.isEmpty ? null : (now ?? DateTime.now());
        boss = v;
      case Piece.quests:
        quests = lines;
      case Piece.rules:
        rules = lines;
    }
  }

  /// "- read 20 pages" → "read 20 pages".
  static String cleanLine(String l) => l.trim().replaceFirst(RegExp(r'^([-*•]|\d+[.)])\s*'), '').trim();

  Map<String, Object?> toJson() => {
    'vision': vision,
    'antiVision': antiVision,
    'mission': mission,
    'boss': boss,
    'quests': quests,
    'rules': rules,
    'stage': stage,
    'bossStarted': bossStarted?.toIso8601String(),
    'missionStarted': missionStarted?.toIso8601String(),
  };

  factory Game.fromJson(Map j) => Game(
    vision: j['vision'] as String? ?? '',
    antiVision: j['antiVision'] as String? ?? '',
    mission: j['mission'] as String? ?? '',
    boss: j['boss'] as String? ?? '',
    quests: List<String>.from((j['quests'] as List?) ?? const []),
    rules: List<String>.from((j['rules'] as List?) ?? const []),
    stage: j['stage'] as int?,
    bossStarted: j['bossStarted'] == null ? null : DateTime.parse(j['bossStarted'] as String),
    missionStarted: j['missionStarted'] == null ? null : DateTime.parse(j['missionStarted'] as String),
  );
}

/// One day of play: the quests done and the interrupts answered.
class DayLog {
  DayLog(this.day, {Set<String>? done, Map<String, String>? notes, this.questCount = 0, this.focusMinutes = 0})
    : done = done ?? {},
      notes = notes ?? {};

  /// yyyy-mm-dd
  final String day;

  /// The quests ticked off (by their text, so editing the list keeps old days honest).
  final Set<String> done;

  /// Interrupt id → answer.
  final Map<String, String> notes;

  /// How many quests there were that day.
  int questCount;

  /// Minutes spent in timeblocks that day.
  int focusMinutes;

  bool get isEmpty => done.isEmpty && focusMinutes == 0 && notes.values.every((v) => v.trim().isEmpty);

  Map<String, Object?> toJson() => {
    'day': day,
    'done': done.toList(),
    'notes': notes,
    'questCount': questCount,
    'focusMinutes': focusMinutes,
  };

  factory DayLog.fromJson(Map j) => DayLog(
    j['day'] as String,
    done: Set<String>.from((j['done'] as List?) ?? const []),
    notes: Map<String, String>.from((j['notes'] as Map?) ?? const {}),
    questCount: j['questCount'] as int? ?? 0,
    focusMinutes: j['focusMinutes'] as int? ?? 0,
  );
}

/// A quest given a block of time: "timeblock tomorrow" from the daily lens.
class Timeblock {
  const Timeblock(this.quest, this.started, this.minutes);
  final String quest;
  final DateTime started;
  final int minutes;

  DateTime get ends => started.add(Duration(minutes: minutes));
  Duration left(DateTime now) {
    final d = ends.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  bool over(DateTime now) => !now.isBefore(ends);

  Map<String, Object?> toJson() => {'quest': quest, 'started': started.toIso8601String(), 'minutes': minutes};
  factory Timeblock.fromJson(Map j) => Timeblock(j['quest'] as String, DateTime.parse(j['started'] as String), j['minutes'] as int);
}

/// One layer of digging: the question the model asked and what you answered.
class Dig {
  const Dig(this.question, this.answer);
  final String question;
  final String answer;

  Map<String, Object?> toJson() => {'q': question, 'a': answer};
  factory Dig.fromJson(Map j) => Dig(j['q'] as String? ?? '', j['a'] as String? ?? '');
}

/// The average Tuesday you refuse (five years of nothing changing) and the one
/// you want (three years out), written as scenes from your own answers.
class Tuesdays {
  const Tuesdays({required this.refuse, required this.want, required this.byModel, this.modelName});
  final String refuse;
  final String want;
  final bool byModel;
  final String? modelName;

  Map<String, Object?> toJson() => {'refuse': refuse, 'want': want, 'byModel': byModel, 'modelName': modelName};
  factory Tuesdays.fromJson(Map j) => Tuesdays(
    refuse: j['refuse'] as String? ?? '',
    want: j['want'] as String? ?? '',
    byModel: j['byModel'] as bool? ?? false,
    modelName: j['modelName'] as String?,
  );
}
