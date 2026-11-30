import 'dart:async';

import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';

/// A timeblock: one quest, a set number of minutes, a countdown. The phone
/// reminds you when it ends, even with Evolve closed.
class FocusPage extends StatefulWidget {
  const FocusPage({super.key});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _stop(EvolveData data, {required bool done}) async {
    await data.stopTimeblock(done: done);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    final t = data.timeblock;
    if (t == null) {
      return HandPage(
        onBack: () => Navigator.pop(context),
        children: const [HandEmpty(title: 'no timeblock.', body: 'Start one from a quest on the today page.')],
      );
    }
    final now = data.clock();
    final left = t.left(now);
    final over = t.over(now);
    final total = t.minutes * 60;
    final clock = '${left.inMinutes.toString().padLeft(2, '0')}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    final ends = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(t.ends), alwaysUse24HourFormat: true);
    return HandPage(
      onBack: () => Navigator.pop(context),
      bottom: InkButton(over ? 'tick it off' : 'done, tick it', trailing: Doodle.tick, onPressed: () => _stop(data, done: true)),
      children: [
        PageIntro(
          title: 'timeblock',
          purpose: '${t.minutes} minutes on one quest, nothing else. The person you are becoming would simply do it.',
          doodle: Doodle.pen,
        ),
        Text(t.quest, style: context.type.contentTitle),
        const SizedBox(height: SpaceTokens.l),
        if (over) MarkedText('time.', mark: 'time', style: context.type.display) else Text(clock, style: context.type.display),
        const SizedBox(height: SpaceTokens.sm),
        HandProgress(fraction: total == 0 ? 1 : (1 - left.inSeconds / total).clamp(0.0, 1.0)),
        const SizedBox(height: SpaceTokens.sm),
        Meta(
          over
              ? 'The ${t.minutes} minutes are up.'
              : data.reminders.supported
              ? 'Ends at $ends. Your phone will remind you, even with Evolve closed.'
              : 'Ends at $ends.',
        ),
        const SizedBox(height: SpaceTokens.l),
        HandLink(over ? 'not done, close it' : 'stop without ticking', onPressed: () => _stop(data, done: false)),
      ],
    );
  }
}

/// Pick a quest and a length, then go.
Future<void> startTimeblock(BuildContext context, EvolveData data) async {
  final started = await showHandSheet<bool>(context, builder: (context) => _StartSheet(data));
  if (started == true && context.mounted) await pushPage(context, const FocusPage());
}

class _StartSheet extends StatefulWidget {
  const _StartSheet(this.data);
  final EvolveData data;

  @override
  State<_StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<_StartSheet> {
  late String? _quest =
      widget.data.game.quests.where((q) => !widget.data.today.done.contains(q)).firstOrNull ?? widget.data.game.quests.firstOrNull;
  int _minutes = 50;

  @override
  Widget build(BuildContext context) {
    final quests = widget.data.game.quests;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('a timeblock', style: context.type.title),
        const SizedBox(height: SpaceTokens.s),
        const Body('One quest, a set time, then tick it off.'),
        const SectionHead('which quest'),
        for (final q in quests)
          ItemRow(
            q,
            leading: PickMark(picked: q == _quest),
            selected: q == _quest,
            onTap: () => setState(() => _quest = q),
          ),
        const SectionHead('how long'),
        Wrap(
          spacing: SpaceTokens.s,
          runSpacing: SpaceTokens.s,
          children: [
            for (final m in EvolveData.timeblockLengths)
              ChoicePill('$m min', selected: m == _minutes, onPressed: () => setState(() => _minutes = m)),
          ],
        ),
        const SizedBox(height: SpaceTokens.l),
        InkButton(
          'start',
          trailing: Doodle.arrow,
          onPressed: _quest == null
              ? null
              : () async {
                  await widget.data.startTimeblock(_quest!, _minutes);
                  if (context.mounted) Navigator.pop(context, true);
                },
        ),
      ],
    );
  }
}
