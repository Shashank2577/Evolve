import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../logic/mirror.dart';
import '../widgets/bits.dart';
import 'answers_page.dart';
import 'day_page.dart';

/// What you wrote, day by day, and the mirror: the last week read back.
class JournalPage extends StatefulWidget {
  const JournalPage(BuildContext context, {super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  MirrorReply? _reply;
  String? _error;
  bool _busy = false;

  Future<void> _read(EvolveData data) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await mirrorOf(data.services).week(data);
      if (mounted) setState(() => _reply = r);
    } catch (e) {
      if (mounted) setState(() => _error = 'The model could not read it: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    final s = data.services;
    return ListenableBuilder(
      listenable: Listenable.merge([data, s.models]),
      builder: (context, _) {
        final mirror = mirrorOf(s);
        final days = data.days;
        final r = data.reset;
        return HandPage(
          wordmark: s.config.wordmark,
          actions: const [ShellActions()],
          bottom: InkButton(
            'read my week',
            busy: _busy,
            trailing: Doodle.eye,
            onPressed: mirror.available && days.isNotEmpty && !_busy ? () => _read(data) : null,
          ),
          children: [
            const PageIntro(
              title: 'journal',
              purpose: 'What you wrote, day by day. The mirror reads your last seven days back: what your behaviour, not your words, says you want.',
              doodle: Doodle.eye,
            ),
            if (!mirror.available) const ModelMissing(),
            if (_error != null) Meta(_error!),
            if (_reply != null) ...[
              const SectionHead('the mirror'),
              Prose(_reply!.text),
              const SizedBox(height: SpaceTokens.s),
              OnDeviceStamp(text: _reply!.stamp),
            ],
            if (r != null) ...[
              const SectionHead('your reset'),
              Door(
                'the reset answers',
                meta: '${r.answers.values.where((a) => a.trim().isNotEmpty).length} written, started ${longDate(context, r.started)}',
                leading: const DoodleIcon(Doodle.pen, size: SizeTokens.icon),
                onTap: () => pushPage(context, AnswersPage(r)),
              ),
            ],
            const SectionHead('days'),
            if (days.isEmpty)
              const HandEmpty(title: 'nothing yet.', body: 'Answer the question for now on the today page, or tick a quest.', doodle: Doodle.pen)
            else
              for (final d in days)
                ItemRow(
                  longDate(context, parseDay(d.day)),
                  meta: _meta(d),
                  onTap: () => pushPage(context, DayPage(d.day)),
                ),
          ],
        );
      },
    );
  }

  String _meta(DayLog d) {
    final n = d.notes.values.where((v) => v.trim().isNotEmpty).length;
    final parts = [
      if (n > 0) '$n ${n == 1 ? 'answer' : 'answers'}',
      if (d.questCount > 0) '${d.done.length} of ${d.questCount} quests',
    ];
    return parts.isEmpty ? 'Nothing written' : parts.join(' · ');
  }
}
