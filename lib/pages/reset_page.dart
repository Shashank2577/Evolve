import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';
import 'answers_page.dart';
import 'build_game_page.dart';
import 'interrupt_page.dart';
import 'question_page.dart';
import 'tuesdays_page.dart';

/// The one-day reset: morning, through the day, evening, then the game.
class ResetPage extends StatefulWidget {
  const ResetPage(BuildContext context, {super.key});

  @override
  State<ResetPage> createState() => _ResetPageState();
}

class _ResetPageState extends State<ResetPage> {
  bool _copied = false;
  bool _refused = false;

  /// The six timed questions as reminders, for the phone's own reminders or calendar.
  String _reminders(EvolveData data) => [
    for (final i in Protocol.timed) '${i.time}  ${data.interruptText(i)}',
    '',
    'On a walk or a commute:',
    for (final i in Protocol.interrupts.where((i) => !i.timed)) '- ${data.interruptText(i)}',
  ].join('\n');

  int _current(ResetRun? r) {
    if (r == null) return 0;
    if (r.finished != null) return 4;
    if (r.answeredIn(Part.morning) < r.totalIn(Part.morning)) return 0;
    if (r.answeredIn(Part.day) == 0) return 1;
    if (r.answeredIn(Part.evening) < r.totalIn(Part.evening)) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final r = data.reset;
        final open = r != null && r.finished == null;
        final next = r?.nextQuestion;
        final step = _current(r);
        final (label, action) = switch ((r, open, next)) {
          (null, _, _) => ('start the reset', () => _start(context, data)),
          (_, false, _) => ('start a new reset', () => _restart(context, data)),
          (_, true, final Question q) when step != 1 => ('carry on', () => pushPage(context, QuestionPage(q))),
          (_, true, final Question q) => (
            'on to the evening',
            () => pushPage(context, QuestionPage(Protocol.of(Part.evening).firstWhere((e) => !r!.answered(e.id), orElse: () => q))),
          ),
          _ => ('build the game', () => pushPage(context, const BuildGamePage())),
        };
        return HandPage(
          wordmark: data.services.config.wordmark,
          actions: const [ShellActions()],
          bottom: data.loaded ? InkButton(label, trailing: Doodle.arrow, onPressed: action) : null,
          children: [
            const PageIntro(
              title: 'reset',
              purpose: 'One full day, once a year or whenever you are fed up. You write every answer yourself; the model on this device only asks back.',
              doodle: Doodle.pen,
            ),
            Steps(const ['morning', 'through the day', 'evening', 'the game'], current: step),
            if (r != null && !open) ...[
              const SizedBox(height: SpaceTokens.sm),
              DoneNote(
                'Reset finished on ${longDate(context, r.finished!)}. You are playing the game now.',
                action: 'read it',
                onAction: () => pushPage(context, AnswersPage(r)),
              ),
            ],
            for (final part in [Part.morning, Part.evening]) ...[
              if (part == Part.evening) ...[
                Door(
                  'two Tuesdays',
                  meta: r?.tuesdays != null
                      ? 'Written. Read them again before the day starts.'
                      : 'The day you refuse and the day you want, as scenes from your answers.',
                  leading: const DoodleIcon(Doodle.sun, size: SizeTokens.icon),
                  onTap: () => pushPage(context, const TuesdaysPage()),
                ),
                ..._day(context, data, r),
              ],
              SectionHead(part.word, note: r == null ? null : '${r.answeredIn(part)} of ${r.totalIn(part)} written'),
              Meta(part.purpose),
              for (final q in Protocol.of(part))
                ItemRow(
                  q.title,
                  meta: q.group,
                  leading: PickMark(picked: r?.answered(q.id) ?? false),
                  aside: '${q.number}',
                  onTap: () async {
                    await data.startReset();
                    if (context.mounted) await pushPage(context, QuestionPage(q));
                  },
                ),
            ],
            SectionHead(Part.game.word),
            Meta(Part.game.purpose),
            Door(
              data.game.isEmpty ? 'build the game' : 'change the game',
              meta: '${data.game.filled} of ${Piece.values.length} pieces written',
              onTap: () => pushPage(context, const BuildGamePage()),
            ),
            if (data.pastResets.isNotEmpty) ...[
              const SectionHead('past resets'),
              for (final p in data.pastResets)
                ItemRow(longDate(context, p.started), meta: '${p.answers.length} answers', onTap: () => pushPage(context, AnswersPage(p))),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _day(BuildContext context, EvolveData data, ResetRun? r) => [
    SectionHead(Part.day.word, note: r == null ? null : '${r.answeredIn(Part.day)} of ${r.totalIn(Part.day)} answered'),
    Meta(Part.day.purpose),
    if (data.reminders.supported) ...[
      SwitchRow(
        title: 'remind me',
        body: data.remindersOn
            ? 'On: the six questions arrive at their times, every day. This phone schedules them; nothing is sent anywhere.'
            : 'The six questions as notifications at their times, every day. This phone schedules them; nothing is sent anywhere.',
        doodle: Doodle.bubble,
        value: data.remindersOn,
        onChanged: (v) async {
          final ok = await data.setReminders(v);
          if (!ok && mounted) setState(() => _refused = true);
        },
      ),
      if (_refused && !data.remindersOn)
        const Meta(
          'Notifications are off for Evolve. Turn them on in the system settings, or copy the questions into your calendar below.',
        ),
    ],
    const SizedBox(height: SpaceTokens.s),
    if (_copied)
      const DoneNote('Copied. Paste them into your reminders or calendar, one at each time, with the question in it.')
    else
      Align(
        alignment: Alignment.centerLeft,
        child: PillButton(
          'copy as reminders',
          leading: Doodle.share,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: _reminders(data)));
            if (mounted) setState(() => _copied = true);
          },
        ),
      ),
    for (final i in Protocol.interrupts)
      ItemRow(
        i.time,
        meta: data.interruptText(i),
        leading: PickMark(picked: r?.answered(i.id) ?? false),
        onTap: () async {
          await data.startReset();
          if (context.mounted) await pushPage(context, InterruptPage(i));
        },
      ),
  ];

  Future<void> _start(BuildContext context, EvolveData data) async {
    final r = await data.startReset();
    if (context.mounted) await pushPage(context, QuestionPage(r.nextQuestion ?? Protocol.written.first));
  }

  Future<void> _restart(BuildContext context, EvolveData data) async {
    final ok = await confirmSheet(
      context,
      title: 'a new reset?',
      body: 'The last one is kept under past resets, and your game stays as it is until you change it in the evening.',
      confirm: 'start it',
    );
    if (ok && context.mounted) await _start(context, data);
  }
}
