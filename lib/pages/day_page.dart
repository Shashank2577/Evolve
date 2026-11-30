import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';

/// One day: the questions it brought and what you wrote, and the quests done.
class DayPage extends StatelessWidget {
  const DayPage(this.day, {super.key});
  final String day;

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    final d = data.day(day) ?? DayLog(day);
    final notes = [
      for (final i in Protocol.interrupts)
        if ((d.notes[i.id] ?? '').trim().isNotEmpty) (i, d.notes[i.id]!.trim()),
    ];
    return HandPage(
      onBack: () => Navigator.pop(context),
      children: [
        PageIntro(title: 'one day', purpose: longDate(context, parseDay(day)), doodle: Doodle.pen),
        if (notes.isEmpty) const Meta('No questions answered this day.'),
        for (final (i, text) in notes) ...[SectionHead(i.time, note: data.interruptText(i)), Prose(text)],
        if (d.questCount > 0) ...[
          SectionHead(
            'quests',
            note: '${d.done.length} of ${d.questCount} done${d.focusMinutes > 0 ? ', ${d.focusMinutes} min in timeblocks' : ''}',
          ),
          if (d.done.isEmpty) const Meta('None done.') else Prose([for (final q in d.done) '- $q'].join('\n')),
        ],
      ],
    );
  }
}
