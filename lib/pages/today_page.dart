import 'dart:async';

import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';
import 'focus_page.dart';
import 'interrupt_page.dart';
import 'question_page.dart';

/// Home: before the reset, the way into it; after, today's quests and the
/// question the time of day brings.
class TodayPage extends StatefulWidget {
  const TodayPage(BuildContext context, {super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  StreamSubscription<String?>? _taps;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    final data = EvolveData.of(context);
    // A reminder tapped opens its question; the timeblock one opens the timer.
    _taps = data.reminders.taps.listen(_open);
    // The reminder that opened the app, once per run (this page is rebuilt with each tab).
    if (!data.launchHandled) {
      data.launchHandled = true;
      data.reminders.launchPayload().then(_open);
    }
    // The timeblock line counts down.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => mounted && data.timeblock != null ? setState(() {}) : null);
  }

  void _open(String? payload) {
    if (payload == null || !mounted) return;
    if (payload == 'timer') {
      pushPage(context, const FocusPage());
    } else if (Protocol.interrupts.any((i) => i.id == payload)) {
      pushPage(context, InterruptPage(Protocol.interrupt(payload)));
    }
  }

  @override
  void dispose() {
    _taps?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    final s = data.services;
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final now = data.clock();
        final day = now.hour >= 6 && now.hour < 18;
        final g = data.game;
        final playing = !g.isEmpty;
        final r = data.reset;
        final inReset = r != null && r.finished == null;
        return HandPage(
          wordmark: s.config.wordmark,
          actions: const [ShellActions()],
          bottom: playing || !data.loaded
              ? null
              : InkButton(
                  inReset ? 'carry on' : 'start the reset',
                  trailing: Doodle.arrow,
                  onPressed: () async {
                    final run = await data.startReset();
                    final q = run.nextQuestion;
                    if (q != null && context.mounted) await pushPage(context, QuestionPage(q));
                  },
                ),
          children: [
            const SizedBox(height: SpaceTokens.m),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(child: Text(greeting(now), style: context.type.headline)),
                const SizedBox(width: SpaceTokens.sm),
                DoodleIcon(day ? Doodle.sun : Doodle.moon, size: 32, color: context.colors.pencil, tilt: -10),
              ],
            ),
            Text(longDate(context, now), style: context.type.caption),
            if (!data.loaded) const SizedBox.shrink() else if (!playing) ..._beforeGame(context, data) else ..._playing(context, data),
            ..._question(context, data, now),
          ],
        );
      },
    );
  }

  List<Widget> _beforeGame(BuildContext context, EvolveData data) {
    final r = data.reset;
    final inReset = r != null && r.finished == null;
    return [
      const SizedBox(height: SpaceTokens.xl),
      MarkedText(inReset ? 'the reset is open.' : 'one day.', mark: inReset ? 'open' : 'one day', style: context.type.title),
      const SizedBox(height: SpaceTokens.xs),
      if (!inReset)
        const Body(
          'Set aside a whole day. In the morning you write down the life you have learned to tolerate and the one you want. '
          'Through the day six questions break the autopilot. In the evening it becomes a game you play every day after.',
        )
      else
        Body(
          '${r.answeredIn(Part.morning)} of ${r.totalIn(Part.morning)} morning questions, '
          '${r.answeredIn(Part.day)} of ${r.totalIn(Part.day)} daytime questions and '
          '${r.answeredIn(Part.evening)} of ${r.totalIn(Part.evening)} evening questions written.',
        ),
    ];
  }

  List<Widget> _playing(BuildContext context, EvolveData data) {
    final g = data.game;
    final t = data.today;
    final streak = data.streak;
    final boss = data.bossDay;
    return [
      const SizedBox(height: SpaceTokens.xl),
      if (streak == 0)
        Text('no streak yet.', style: context.type.title)
      else
        MarkedText('$streak-day streak.', mark: '$streak-day', style: context.type.title),
      const SizedBox(height: SpaceTokens.xs),
      Meta(
        '${data.xp} XP${boss == null ? '' : ' · boss fight, day $boss'}${t.focusMinutes > 0 ? ' · ${t.focusMinutes} min focused today' : ''}',
      ),
      SectionHead('quests', note: g.quests.isEmpty ? null : '${t.done.where(g.quests.contains).length} of ${g.quests.length} done today'),
      if (g.quests.isEmpty)
        Door(
          'add the quests',
          meta: 'The 2 or 3 things the person you are becoming would simply do.',
          onTap: () => editPiece(context, data, Piece.quests),
        )
      else
        for (final q in g.quests)
          ItemRow(
            q,
            leading: PickMark(picked: t.done.contains(q)),
            caption: t.done.contains(q) ? '+${EvolveData.xpPerQuest} XP' : null,
            onTap: () => data.toggleQuest(q),
          ),
      if (data.timeblock != null)
        Door(
          data.timeblock!.over(data.clock())
              ? 'timeblock: time is up'
              : 'timeblock: ${data.timeblock!.left(data.clock()).inMinutes + 1} min left',
          meta: data.timeblock!.quest,
          leading: const DoodleIcon(Doodle.pen, size: SizeTokens.icon),
          onTap: () => pushPage(context, const FocusPage()),
        )
      else if (g.quests.isNotEmpty) ...[
        const SizedBox(height: SpaceTokens.s),
        HandLink('start a timeblock', onPressed: () => startTimeblock(context, data)),
      ],
      if (g.antiVision.isNotEmpty || g.vision.isNotEmpty) ...[
        const SectionHead('remember'),
        if (g.vision.isNotEmpty) ItemRow('win', meta: g.vision),
        if (g.antiVision.isNotEmpty) ItemRow('stake', meta: g.antiVision),
      ],
    ];
  }

  List<Widget> _question(BuildContext context, EvolveData data, DateTime now) {
    if (!data.loaded) return const [];
    final due = Protocol.dueAt(now);
    final next = Protocol.nextAfter(now);
    final i = due ?? Protocol.interrupt('w.smallest');
    final written = (data.today.notes[i.id] ?? '').trim();
    return [
      SectionHead(
        'the question for now',
        note: due == null
            ? 'for the morning; the first timed one comes at ${next!.time}'
            : 'from ${due.time}${next == null ? '' : ', next at ${next.time}'}',
      ),
      Text(data.interruptText(i), style: context.type.reading),
      if (written.isNotEmpty) ...[const SizedBox(height: SpaceTokens.s), Meta('You wrote: $written', maxLines: 2)],
      Door(written.isEmpty ? 'answer it' : 'change it', onTap: () => pushPage(context, InterruptPage(i))),
    ];
  }
}
