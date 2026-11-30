import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';

/// A reset read back: every question and what you wrote.
class AnswersPage extends StatelessWidget {
  const AnswersPage(this.run, {super.key});
  final ResetRun run;

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    return HandPage(
      onBack: () => Navigator.pop(context),
      children: [
        PageIntro(
          title: 'the reset',
          purpose: 'Started ${longDate(context, run.started)}. Your words, as you wrote them.',
          doodle: Doodle.pen,
        ),
        if (run.tuesdays != null) ...[
          const SectionHead('two Tuesdays'),
          Meta('The one you refuse'),
          Prose(run.tuesdays!.refuse),
          const SizedBox(height: SpaceTokens.sm),
          Meta('The one you want'),
          Prose(run.tuesdays!.want),
        ],
        for (final part in [Part.morning, Part.day, Part.evening]) ...[
          SectionHead(part.word, note: '${run.answeredIn(part)} of ${run.totalIn(part)} written'),
          if (part == Part.day)
            for (final i in Protocol.interrupts)
              if (run.answered(i.id)) ...[
                const SizedBox(height: SpaceTokens.sm),
                Meta('${i.time}: ${data.interruptText(i)}'),
                const SizedBox(height: SpaceTokens.xs),
                Prose(run.answer(i.id)),
              ],
          if (part != Part.day)
            for (final q in Protocol.of(part))
              if (run.answered(q.id)) ...[
                const SizedBox(height: SpaceTokens.sm),
                Meta('${q.number}. ${q.text}'),
                const SizedBox(height: SpaceTokens.xs),
                Prose(run.answer(q.id)),
                if ((run.pushes[q.id] ?? '').isNotEmpty) Meta('Asked back: ${run.pushes[q.id]}'),
                for (final (i, d) in (run.threads[q.id] ?? const <Dig>[]).indexed)
                  Padding(
                    padding: EdgeInsets.only(left: SpaceTokens.sm * (i + 1), top: SpaceTokens.s),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Meta('Layer ${i + 1}: ${d.question}'), Body(d.answer)],
                    ),
                  ),
              ],
        ],
      ],
    );
  }
}
