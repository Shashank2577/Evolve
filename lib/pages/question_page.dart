import 'package:base_core/base_core.dart';
import 'package:base_voice/base_voice.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/protocol.dart';
import '../logic/mirror.dart';
import '../widgets/bits.dart';
import 'dig_page.dart';

/// One question of the reset, one answer in your own words. "next" keeps it
/// and goes to the next question of the same part.
class QuestionPage extends StatefulWidget {
  const QuestionPage(this.question, {super.key});
  final Question question;

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  late final EvolveData _data = EvolveData.of(context);
  late final _answer = TextEditingController(text: _data.reset?.answer(widget.question.id) ?? '');

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Question? get _next {
    final list = Protocol.of(widget.question.part);
    final i = list.indexOf(widget.question);
    return i + 1 < list.length ? list[i + 1] : null;
  }

  Future<void> _keep({required bool go}) async {
    if (_answer.text.trim() != (_data.reset?.answer(widget.question.id) ?? '')) {
      await _data.answer(widget.question.id, _answer.text);
    }
    if (!mounted || !go) return;
    final next = _next;
    if (next == null) {
      Navigator.pop(context);
    } else {
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => QuestionPage(next)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final list = Protocol.of(q.part);
    final n = list.indexOf(q) + 1;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        // Leaving with the back doodle or gesture keeps what was written.
        if (didPop) _keep(go: false);
      },
      child: HandPage(
        onBack: () => Navigator.pop(context),
        bottom: InkButton(_next == null ? 'done' : 'next', trailing: Doodle.arrow, onPressed: () => _keep(go: true)),
        children: [
          StepHead(q.number, '${q.part.word} · ${q.group}'),
          Meta('$n of ${list.length} this ${q.part == Part.evening ? 'evening' : 'morning'}'),
          const SizedBox(height: SpaceTokens.m),
          Text(q.text, style: context.type.reading),
          if (q.hint != null) ...[const SizedBox(height: SpaceTokens.xs), Meta(q.hint!)],
          const SizedBox(height: SpaceTokens.m),
          HandField(controller: _answer, placeholder: 'write it the way you would say it to no one', minHeight: 200, leading: Doodle.pen),
          const SizedBox(height: SpaceTokens.s),
          DictateLink(controller: _answer),
          PushBox(
            question: q.text,
            answer: _answer,
            initial: _data.reset?.pushes[q.id],
            onPushed: (text) => _data.setPush(q.id, text),
            onDig: () async {
              await _keep(go: false);
              if (context.mounted) await pushPage(context, DigPage(q, _answer.text.trim()));
              if (mounted) setState(() {});
            },
          ),
          if (Mirror.draftSources.containsKey(q.id)) DraftBox(question: q, answer: _answer),
          if ((_data.reset?.threads[q.id] ?? const []).isNotEmpty) ...[
            const SizedBox(height: SpaceTokens.s),
            Meta('Dug ${_data.reset!.threads[q.id]!.length} of ${Mirror.digLayers} layers under this answer.'),
          ],
        ],
      ),
    );
  }
}
