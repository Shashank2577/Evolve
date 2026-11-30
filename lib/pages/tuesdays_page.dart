import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../widgets/bits.dart';

/// The same ordinary day twice: five years of nothing changing, and three
/// years into the life you want. Written from your own morning answers.
class TuesdaysPage extends StatefulWidget {
  const TuesdaysPage({super.key});

  @override
  State<TuesdaysPage> createState() => _TuesdaysPageState();
}

class _TuesdaysPageState extends State<TuesdaysPage> {
  bool _busy = false;
  String? _error;

  Future<void> _write(EvolveData data) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final t = await mirrorOf(data.services).tuesdays(data);
      await data.setTuesdays(t);
    } catch (e) {
      if (mounted) setState(() => _error = 'The model could not write them: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data, data.services.models]),
      builder: (context, _) {
        final r = data.reset;
        final t = r?.tuesdays;
        final ready = (r?.answered('anti.five') ?? false) && (r?.answered('vision.tuesday') ?? false);
        final mirror = mirrorOf(data.services);
        return HandPage(
          onBack: () => Navigator.pop(context),
          bottom: InkButton(
            t == null ? 'write them' : 'write them again',
            busy: _busy,
            trailing: Doodle.pen,
            onPressed: ready && mirror.available && !_busy ? () => _write(data) : null,
          ),
          children: [
            const PageIntro(
              title: 'two Tuesdays',
              purpose: 'One ordinary day, twice: if nothing changes for five years, and three years into the life you want. Built only from what you wrote this morning.',
              doodle: Doodle.sun,
            ),
            if (!ready) const Meta('Answer "five more years" and "a Tuesday in three years" in the morning part first.'),
            if (!mirror.available) const ModelMissing(),
            if (_error != null) Meta(_error!),
            if (t != null) ..._scenes(context, t),
          ],
        );
      },
    );
  }

  List<Widget> _scenes(BuildContext context, Tuesdays t) => [
    _head(context, Doodle.moon, 'the Tuesday you refuse', 'nothing changes for five years'),
    Prose(t.refuse),
    const SizedBox(height: SpaceTokens.l),
    const HandDivider(seed: 7),
    _head(context, Doodle.sun, 'the Tuesday you want', 'three years from now'),
    Prose(t.want),
    const SizedBox(height: SpaceTokens.sm),
    OnDeviceStamp(text: t.byModel ? 'Written by ${t.modelName ?? 'the model'} on this device' : 'Demo: your own sentences, not a model'),
  ];

  Widget _head(BuildContext context, Doodle d, String title, String note) => Padding(
    padding: const EdgeInsets.only(top: SpaceTokens.xl, bottom: SpaceTokens.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DoodleIcon(d, size: 30, color: context.colors.pencil, tilt: -8),
        const SizedBox(width: SpaceTokens.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.type.title),
              Meta(note),
            ],
          ),
        ),
      ],
    ),
  );
}
