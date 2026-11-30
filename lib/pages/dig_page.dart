import 'package:base_core/base_core.dart';
import 'package:base_voice/base_voice.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';
import '../logic/mirror.dart';
import '../widgets/bits.dart';

/// Five layers under one answer. The model asks, you write; each layer sits
/// a little further in, so the page looks like what it is: digging.
class DigPage extends StatefulWidget {
  const DigPage(this.question, this.answer, {super.key});
  final Question question;
  final String answer;

  @override
  State<DigPage> createState() => _DigPageState();
}

class _DigPageState extends State<DigPage> {
  late final EvolveData _data = EvolveData.of(context);
  late final List<Dig> _layers = List.of(_data.reset?.threads[widget.question.id] ?? const []);
  final _reply = TextEditingController();
  String? _asking;
  MirrorReply? _last;
  String? _error;
  bool _busy = false;

  bool get _done => _layers.length >= Mirror.digLayers;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_done && mirrorOf(_data.services).available) _next();
    });
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await mirrorOf(_data.services).dig(widget.question.text, widget.answer, _layers);
      if (mounted) {
        setState(() {
          _asking = r.text;
          _last = r;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'The model could not ask: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _goDown() async {
    final text = _reply.text.trim();
    if (_asking == null || text.isEmpty) return;
    _layers.add(Dig(_asking!, text));
    _reply.clear();
    _asking = null;
    await _data.setThread(widget.question.id, _layers);
    if (!mounted) return;
    setState(() {});
    if (!_done) await _next();
  }

  Widget _layer(int depth, Widget child) => Padding(
    padding: EdgeInsets.only(left: SpaceTokens.sm * depth, top: SpaceTokens.m),
    child: child,
  );

  Widget _asked(String q) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: DoodleIcon(Doodle.curl, size: SizeTokens.iconSmall, color: context.colors.pencil),
      ),
      const SizedBox(width: SpaceTokens.s),
      Expanded(child: Text(q, style: context.type.reading)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final mirror = mirrorOf(_data.services);
    final depth = _layers.length;
    return HandPage(
      onBack: () => Navigator.pop(context),
      bottom: _done
          ? InkButton('keep it', trailing: Doodle.tick, onPressed: () => Navigator.pop(context))
          : InkButton('go down', busy: _busy, trailing: Doodle.arrow, onPressed: _asking != null && !_busy ? _goDown : null),
      children: [
        const PageIntro(
          title: 'dig deeper',
          purpose: 'Five layers under your answer. The model on this device asks; only you answer. Stop when it gets true.',
          doodle: Doodle.curl,
        ),
        MarkedText(
          _done ? 'all 5 layers down.' : 'layer ${depth + 1} of ${Mirror.digLayers}',
          mark: _done ? '5 layers' : 'layer ${depth + 1}',
          style: context.type.title,
        ),
        const SizedBox(height: SpaceTokens.s),
        Meta('${widget.question.title}: ${widget.answer}', maxLines: 3),
        for (var i = 0; i < _layers.length; i++)
          _layer(
            i + 1,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _asked(_layers[i].question),
                const SizedBox(height: SpaceTokens.xs),
                Body(_layers[i].answer),
              ],
            ),
          ),
        if (!mirror.available) ...[const SizedBox(height: SpaceTokens.m), const ModelMissing()],
        if (_error != null) Meta(_error!),
        if (_busy) _layer(depth + 1, const Meta('Reading what you wrote, on this device…')),
        if (_asking != null && !_done)
          _layer(
            depth + 1,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _asked(_asking!),
                const SizedBox(height: SpaceTokens.s),
                HandField(controller: _reply, placeholder: 'one layer down…', minHeight: 96, leading: Doodle.pen),
                const SizedBox(height: SpaceTokens.s),
                DictateLink(controller: _reply),
              ],
            ),
          ),
        if (_last != null) ...[const SizedBox(height: SpaceTokens.sm), OnDeviceStamp(text: _last!.stamp)],
        if (_layers.isNotEmpty && !_done) ...[
          const SizedBox(height: SpaceTokens.s),
          HandLink('stop here, keep it', onPressed: () => Navigator.pop(context)),
        ],
      ],
    );
  }
}
