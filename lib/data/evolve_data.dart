import 'dart:async';

import 'package:base_core/base_core.dart';
import 'package:base_reminders/base_reminders.dart';
import 'package:flutter/widgets.dart';

import 'models.dart';
import 'protocol.dart';

/// Everything Evolve keeps, in the app's JsonStore on this device: the reset
/// in progress (and past ones), the game board, and one log per day played.
/// One per [BaseServices]; reach it with `EvolveData.of(context)`.
class EvolveData extends ChangeNotifier {
  EvolveData._(this.services, this.clock, this.reminders) {
    services.settings.addListener(_onSettings);
  }

  final BaseServices services;

  /// The time, replaceable in tests.
  final DateTime Function() clock;
  JsonStore get _store => services.store;

  static const _resetKey = 'evolve.reset';
  static const _pastKey = 'evolve.resets';
  static const _gameKey = 'evolve.game';
  static const _daysKey = 'evolve.days';
  static const _prefsKey = 'evolve.prefs';
  static const _timerKey = 'evolve.timeblock';

  /// How far ahead the daily reminders are scheduled; opening the app tops them up.
  static const reminderDays = 7;

  /// Replaced in tests.
  static Reminders Function() remindersFactory = () => Reminders.forApp('Evolve');

  /// XP for each quest ticked off.
  static const xpPerQuest = 10;

  static final _instances = Expando<EvolveData>('evolve');

  static EvolveData of(BuildContext context) => forServices(BaseScope.of(context));

  static EvolveData forServices(BaseServices s, {DateTime Function()? clock, Reminders? reminders}) =>
      _instances[s] ??= EvolveData._(s, clock ?? DateTime.now, reminders ?? remindersFactory()).._load();

  /// Local notifications (the device schedules them; nothing is sent).
  final Reminders reminders;

  ResetRun? _reset;
  final List<ResetRun> _past = [];
  Game _game = Game();
  final Map<String, DayLog> _days = {};
  bool loaded = false;

  /// Whether the reminder that opened the app has been handled this run.
  bool launchHandled = false;
  bool _remindersOn = false;
  Timeblock? _timeblock;

  /// The six daily questions arrive as notifications.
  bool get remindersOn => _remindersOn;

  /// The timeblock running now, if any.
  Timeblock? get timeblock => _timeblock;
  late Future<void> ready;

  /// The reset in progress or the last one finished; null before the first.
  ResetRun? get reset => _reset;
  List<ResetRun> get pastResets => List.unmodifiable(_past);
  Game get game => _game;

  /// Days with something in them, newest first.
  List<DayLog> get days => [
    for (final d in _days.values)
      if (!d.isEmpty) d,
  ]..sort((a, b) => b.day.compareTo(a.day));

  DayLog get today => _days[dayKey(clock())] ?? DayLog(dayKey(clock()), questCount: _game.quests.length);

  DayLog? day(String key) => _days[key];

  void _load() {
    ready = () async {
      final r = await _store.read(_resetKey);
      final past = (await _store.read(_pastKey) as List?) ?? const [];
      final g = await _store.read(_gameKey);
      final d = (await _store.read(_daysKey) as List?) ?? const [];
      final prefs = await _store.read(_prefsKey);
      final timer = await _store.read(_timerKey);
      _remindersOn = prefs is Map && prefs['reminders'] == true;
      _timeblock = timer is Map ? Timeblock.fromJson(timer) : null;
      _reset = r is Map ? ResetRun.fromJson(r) : null;
      _past
        ..clear()
        ..addAll(past.cast<Map>().map(ResetRun.fromJson));
      _game = g is Map ? Game.fromJson(g) : Game();
      _days
        ..clear()
        ..addEntries(d.cast<Map>().map(DayLog.fromJson).map((x) => MapEntry(x.day, x)));
      loaded = true;
      notifyListeners();
      // Top the daily reminders up to a week ahead each time the app starts.
      if (_remindersOn) await _scheduleDaily();
    }();
  }

  /// After "wipe everything" the store is empty and onboarding shows again:
  /// forget what is in memory too.
  void _onSettings() {
    if (!services.settings.onboarded && (_reset != null || !_game.isEmpty || _days.isNotEmpty || _remindersOn || _timeblock != null)) {
      _reset = null;
      _remindersOn = false;
      _timeblock = null;
      unawaited(reminders.cancelGroup('daily'));
      unawaited(reminders.cancelGroup('timer'));
      _past.clear();
      _game = Game();
      _days.clear();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    notifyListeners();
    await _store.write(_resetKey, _reset?.toJson());
    await _store.write(_pastKey, [for (final r in _past) r.toJson()]);
    await _store.write(_gameKey, _game.toJson());
    await _store.write(_daysKey, [for (final d in _days.values) d.toJson()]);
    await _store.write(_prefsKey, {'reminders': _remindersOn});
    await _store.write(_timerKey, _timeblock?.toJson());
  }

  // ---- reminders

  /// The six timed questions for the next [reminderDays] days, as notifications.
  List<Reminder> dailyPlan() {
    final now = clock();
    return [
      for (var d = 0; d < reminderDays; d++)
        for (final i in Protocol.timed)
          Reminder(
            at: DateTime(now.year, now.month, now.day + d, i.hour!, i.minute),
            title: 'evolve · ${i.time}',
            body: interruptText(i),
            payload: i.id,
          ),
    ];
  }

  Future<int> _scheduleDaily() => reminders.replaceGroup('daily', dailyPlan(), now: clock());

  /// Turns the daily reminders on (asking for permission) or off. Returns
  /// false when the person refused notifications.
  Future<bool> setReminders(bool on) async {
    if (on && !await reminders.enable()) return false;
    _remindersOn = on;
    if (on) {
      await _scheduleDaily();
    } else {
      await reminders.cancelGroup('daily');
    }
    await _save();
    return true;
  }

  // ---- timeblocks

  static const timeblockLengths = [25, 50, 90];

  /// Starts [minutes] on [quest]; the phone reminds when the time is up
  /// (if notifications are allowed).
  Future<void> startTimeblock(String quest, int minutes) async {
    final t = Timeblock(quest, clock(), minutes);
    _timeblock = t;
    await _save();
    if (reminders.supported && await reminders.enable()) {
      await reminders.replaceGroup('timer', [
        Reminder(at: t.ends, title: 'timeblock done', body: '$minutes minutes on "$quest". Tick it off in Evolve.', payload: 'timer'),
      ], now: clock());
    }
  }

  /// Ends the timeblock; the minutes spent count for today, and [done] ticks
  /// the quest off.
  Future<void> stopTimeblock({required bool done}) async {
    final t = _timeblock;
    if (t == null) return;
    final now = clock();
    final spent = (now.isBefore(t.ends) ? now : t.ends).difference(t.started).inMinutes;
    final d = _dayFor(now)..focusMinutes += spent.clamp(0, t.minutes);
    if (done && _game.quests.contains(t.quest)) d.done.add(t.quest);
    _timeblock = null;
    await reminders.cancelGroup('timer');
    await _save();
  }

  // ---- the reset

  /// Starts a reset (or keeps the one in progress). A finished reset is kept
  /// under [pastResets] and a new one begins.
  Future<ResetRun> startReset() async {
    final r = _reset;
    if (r != null && r.finished == null) return r;
    if (r != null) _past.insert(0, r);
    _reset = ResetRun(started: clock());
    await _save();
    return _reset!;
  }

  Future<void> answer(String id, String text) async {
    final r = _reset ?? await startReset();
    r.answers[id] = text.trim();
    // The daytime questions also go in today's log, so the journal has them.
    if (id.startsWith('i.') || id.startsWith('w.')) _dayFor(clock()).notes[id] = text.trim();
    await _save();
  }

  Future<void> setPush(String id, String question) async {
    final r = _reset ?? await startReset();
    r.pushes[id] = question.trim();
    await _save();
  }

  Future<void> setThread(String id, List<Dig> layers) async {
    final r = _reset ?? await startReset();
    r.threads[id] = List.of(layers);
    await _save();
  }

  Future<void> setTuesdays(Tuesdays t) async {
    final r = _reset ?? await startReset();
    r.tuesdays = t;
    await _save();
  }

  /// Adds a quest to the board (no duplicates).
  Future<void> addQuest(String quest) async {
    final q = Game.cleanLine(quest);
    if (q.isEmpty || _game.quests.contains(q)) return;
    _game.quests = [..._game.quests, q];
    _dayFor(clock()).questCount = _game.quests.length;
    await _save();
  }

  /// All you wrote for these question ids, as one text (for the model).
  String answersFor(Iterable<String> ids) {
    final r = _reset;
    if (r == null) return '';
    return [
      for (final id in ids)
        if (r.answered(id)) '${Protocol.written.where((q) => q.id == id).map((q) => q.title).firstOrNull ?? id}: ${r.answer(id)}',
    ].join('\n');
  }

  /// The board as the evening answers fill it: compressed anti-vision and
  /// vision, the year and month lenses, the daily lens as quests. Pieces
  /// already written are kept.
  Game draftGame() {
    final r = _reset;
    final g = Game.fromJson(_game.toJson());
    if (r == null) return g;
    final now = clock();
    void fill(Piece p, String id) {
      if (g.text(p).trim().isEmpty && r.answered(id)) g.set(p, r.answer(id), now: now);
    }

    fill(Piece.antiVision, 'eve.refuse');
    fill(Piece.vision, 'eve.building');
    fill(Piece.mission, 'lens.year');
    fill(Piece.boss, 'lens.month');
    fill(Piece.quests, 'lens.day');
    return g;
  }

  /// Saves the board and closes the reset: from now on Evolve is the game.
  Future<void> finishReset(Game board) async {
    _game = board;
    _reset?.finished ??= clock();
    _dayFor(clock()).questCount = _game.quests.length;
    await _save();
  }

  // ---- the game

  Future<void> setPiece(Piece p, String value) async {
    _game.set(p, value, now: clock());
    if (p == Piece.quests) _dayFor(clock()).questCount = _game.quests.length;
    await _save();
  }

  Future<void> setStage(int? stage) async {
    _game.stage = stage;
    await _save();
  }

  DayLog _dayFor(DateTime t) => _days.putIfAbsent(dayKey(t), () => DayLog(dayKey(t), questCount: _game.quests.length));

  Future<void> toggleQuest(String quest) async {
    final d = _dayFor(clock())..questCount = _game.quests.length;
    if (!d.done.remove(quest)) d.done.add(quest);
    await _save();
  }

  /// An interrupt answered on a normal day of play (after the reset).
  Future<void> note(String interruptId, String text) async {
    _dayFor(clock()).notes[interruptId] = text.trim();
    await _save();
  }

  int get xp => _days.values.fold(0, (n, d) => n + d.done.length * xpPerQuest);

  /// Days in a row, up to today, with at least one quest done. Today counts
  /// once something is done; an untouched today doesn't break the streak.
  int get streak {
    var t = clock();
    if (today.done.isEmpty) t = t.subtract(const Duration(days: 1));
    var n = 0;
    while ((_days[dayKey(t)]?.done.isNotEmpty ?? false)) {
      n++;
      t = t.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Day of the boss fight (1 on the day it was set), or null with no boss.
  int? get bossDay => _dayOf(_game.bossStarted, _game.boss);

  int? get missionDay => _dayOf(_game.missionStarted, _game.mission);

  int? _dayOf(DateTime? start, String text) {
    if (start == null || text.trim().isEmpty) return null;
    final a = DateTime(start.year, start.month, start.day);
    final now = clock();
    return DateTime(now.year, now.month, now.day).difference(a).inDays + 1;
  }

  /// Notes from the last [n] days (newest first), for the mirror.
  List<DayLog> lastDays(int n) {
    final from = dayKey(clock().subtract(Duration(days: n - 1)));
    return [
      for (final d in days)
        if (d.day.compareTo(from) >= 0) d,
    ];
  }

  /// The identity the reset said you would have to give up (for the walking question).
  String get oldIdentity {
    final a = _reset?.answer('anti.identity') ?? '';
    if (a.isEmpty) return 'the person I have been';
    final first = a.split(RegExp(r'(?<=[.!?])\s|\n')).first.trim();
    return first.length > 80 ? '${first.substring(0, 80)}…' : first;
  }

  String interruptText(Interrupt i) => i.text.replaceAll('{identity}', '"$oldIdentity"');
}
