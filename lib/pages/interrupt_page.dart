import 'package:base_core/base_core.dart';
import 'package:base_voice/base_voice.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';

/// A question that comes up during the day. On the day of the reset it is
/// part of the reset; on every day after, it goes in that day's journal.
class InterruptPage extends StatefulWidget {
  const InterruptPage(this.interrupt, {super.key});
  final Interrupt interrupt;

  @override
  State<InterruptPage> createState() => _InterruptPageState();
}

class _InterruptPageState extends State<InterruptPage> {
  late final EvolveData _data = EvolveData.of(context);
  bool get _inReset => _data.reset != null && _data.reset!.finished == null;
  late final _answer = TextEditingController(
    text: _inReset ? _data.reset!.answer(widget.interrupt.id) : (_data.today.notes[widget.interrupt.id] ?? ''),
  );

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _keep() async {
    if (_inReset) {
      await _data.answer(widget.interrupt.id, _answer.text);
    } else {
      await _data.note(widget.interrupt.id, _answer.text);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.interrupt;
    final text = _data.interruptText(i);
    return HandPage(
      onBack: () => Navigator.pop(context),
      bottom: InkButton('keep it', onPressed: _keep),
      children: [
        PageIntro(
          title: i.timed ? i.time : 'on a walk',
          purpose: _inReset
              ? 'Part of your reset. Answer it where you are, in a line or two.'
              : 'Goes in today\'s journal. Answer it where you are, in a line or two.',
          doodle: Doodle.curl,
        ),
        Text(text, style: context.type.reading),
        const SizedBox(height: SpaceTokens.m),
        HandField(controller: _answer, placeholder: 'right now…', minHeight: 140, leading: Doodle.pen),
        const SizedBox(height: SpaceTokens.s),
        DictateLink(controller: _answer),
        PushBox(question: text, answer: _answer),
      ],
    );
  }
}
