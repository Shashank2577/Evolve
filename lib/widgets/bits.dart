import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../app_config.dart';
import '../data/evolve_data.dart';
import '../data/protocol.dart';
import '../logic/mirror.dart';

/// One mirror per app run (it numbers its sessions).
final _mirrors = Expando<Mirror>('mirror');
Mirror mirrorOf(BaseServices s) => _mirrors[s] ??= Mirror(s);

/// Says the model is missing and offers the models page.
class ModelMissing extends StatelessWidget {
  const ModelMissing({super.key});

  @override
  Widget build(BuildContext context) {
    final s = BaseScope.of(context);
    final spec = s.models.spec(AppModels.gemma);
    return DoneNote(
      'The mirror needs ${spec.name} on this device (${formatBytes(spec.bytes)}, once, shared with the other apps). Writing works without it.',
      action: 'get it',
      onAction: () => pushPage(context, const ModelsPage()),
    );
  }
}

/// Under an answer: "ask me back" sends what you wrote to the local model,
/// which replies with one harder question. It never writes the answer.
class PushBox extends StatefulWidget {
  const PushBox({super.key, required this.question, required this.answer, this.initial, this.onPushed, this.onDig});

  /// Opens the dig-deeper thread; null where there is none (the daytime questions).
  final VoidCallback? onDig;

  final String question;
  final TextEditingController answer;
  final String? initial;
  final ValueChanged<String>? onPushed;

  @override
  State<PushBox> createState() => _PushBoxState();
}

class _PushBoxState extends State<PushBox> {
  MirrorReply? _reply;
  String? _error;
  bool _busy = false;

  Future<void> _push() async {
    final s = BaseScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await mirrorOf(s).push(widget.question, widget.answer.text);
      if (!mounted) return;
      setState(() => _reply = r);
      widget.onPushed?.call(r.text);
    } catch (e) {
      if (mounted) setState(() => _error = 'The model could not answer: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = BaseScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([s.models, widget.answer]),
      builder: (context, _) {
        final mirror = mirrorOf(s);
        final text = _reply?.text ?? widget.initial;
        final enough = widget.answer.text.trim().length >= 20;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: SpaceTokens.sm),
            if (text != null && text.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: DoodleIcon(Doodle.curl, size: SizeTokens.iconSmall, color: context.colors.pencil),
                  ),
                  const SizedBox(width: SpaceTokens.s),
                  Expanded(child: Text(text, style: context.type.reading)),
                ],
              ),
              const SizedBox(height: SpaceTokens.xs),
              OnDeviceStamp(text: _reply?.stamp ?? 'Asked on this device'),
              const SizedBox(height: SpaceTokens.s),
            ],
            if (_error != null) Meta(_error!),
            if (!mirror.available)
              const ModelMissing()
            else if (_busy)
              const Meta('Reading what you wrote, on this device…')
            else
              Wrap(
                spacing: SpaceTokens.m,
                children: [
                  HandLink(text == null ? 'ask me back' : 'ask another', onPressed: enough ? _push : null),
                  if (widget.onDig != null) HandLink('dig deeper', onPressed: enough ? widget.onDig : null),
                ],
              ),
            if (mirror.available && !enough && !_busy)
              const Meta('Write a sentence or two first; the model only asks about what you wrote.'),
          ],
        );
      },
    );
  }
}

/// For the evening sentences: three drafts built from your morning answers,
/// to tap into the box and then rewrite. You still choose the words.
class DraftBox extends StatefulWidget {
  const DraftBox({super.key, required this.question, required this.answer});
  final Question question;
  final TextEditingController answer;

  @override
  State<DraftBox> createState() => _DraftBoxState();
}

class _DraftBoxState extends State<DraftBox> {
  List<String>? _drafts;
  bool _busy = false;
  String? _error;

  Future<void> _load() async {
    final data = EvolveData.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final d = await mirrorOf(data.services).drafts(widget.question.id, widget.question.text, data);
      if (mounted) setState(() => _drafts = d);
    } catch (e) {
      if (mounted) setState(() => _error = 'The model could not draft: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = BaseScope.of(context);
    final mirror = mirrorOf(s);
    if (!mirror.available) return const SizedBox.shrink();
    final d = _drafts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: SpaceTokens.s),
        if (d == null)
          _busy ? const Meta('Reading your morning answers, on this device…') : HandLink('drafts from my words', onPressed: _load)
        else if (d.isEmpty)
          const Meta('Nothing to draft from yet: answer the morning questions first.')
        else ...[
          const SectionHead('drafts from your words', note: 'Tap one to put it in the box, then make it yours.'),
          for (final x in d) ItemRow(x, titleStyle: context.type.body, doodle: Doodle.pen, onTap: () => widget.answer.text = x),
          const SizedBox(height: SpaceTokens.xs),
          OnDeviceStamp(text: s.ai.isDemo ? 'Demo: your own shortest sentences, not a model' : 'Drafted on this device'),
        ],
        if (_error != null) Meta(_error!),
      ],
    );
  }
}

/// Three quest ideas for the boss fight, each one tap to add.
Future<void> suggestQuests(BuildContext context, EvolveData data) =>
    showHandSheet<void>(context, builder: (context) => _QuestIdeas(data: data));

class _QuestIdeas extends StatefulWidget {
  const _QuestIdeas({required this.data});
  final EvolveData data;

  @override
  State<_QuestIdeas> createState() => _QuestIdeasState();
}

class _QuestIdeasState extends State<_QuestIdeas> {
  List<String>? _ideas;
  final _added = <String>{};
  String? _error;

  @override
  void initState() {
    super.initState();
    mirrorOf(widget.data.services)
        .questIdeas(widget.data.game)
        .then(
          (v) => mounted ? setState(() => _ideas = v) : null,
          onError: (Object e) => mounted ? setState(() => _error = 'The model could not suggest: $e') : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final ideas = _ideas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('quest ideas', style: context.type.title),
        const SizedBox(height: SpaceTokens.s),
        Body(
          widget.data.game.boss.isEmpty
              ? 'Write the boss fight first: the ideas come from it.'
              : 'For the boss fight: ${widget.data.game.boss}',
        ),
        const SizedBox(height: SpaceTokens.sm),
        if (_error != null) Meta(_error!),
        if (ideas == null && _error == null) const Meta('Thinking on this device…'),
        if (ideas != null && ideas.isEmpty && widget.data.game.boss.isNotEmpty) const Meta('No new ideas this time.'),
        for (final q in ideas ?? const <String>[])
          ItemRow(
            q,
            leading: PickMark(picked: _added.contains(q)),
            caption: _added.contains(q) ? 'added to your quests' : 'tap to add',
            onTap: _added.contains(q)
                ? null
                : () async {
                    await widget.data.addQuest(q);
                    if (mounted) setState(() => _added.add(q));
                  },
          ),
        if (ideas != null && ideas.isNotEmpty) ...[
          const SizedBox(height: SpaceTokens.s),
          OnDeviceStamp(text: widget.data.services.ai.isDemo ? 'Demo: written by Evolve, not a model' : 'Suggested on this device'),
        ],
        const SizedBox(height: SpaceTokens.m),
        Center(child: HandLink('done', onPressed: () => Navigator.pop(context))),
      ],
    );
  }
}

/// A sheet to edit one piece of the game.
Future<void> editPiece(BuildContext context, EvolveData data, Piece p) => showHandSheet<void>(
  context,
  builder: (context) => _PieceSheet(data: data, piece: p),
);

class _PieceSheet extends StatefulWidget {
  const _PieceSheet({required this.data, required this.piece});
  final EvolveData data;
  final Piece piece;

  @override
  State<_PieceSheet> createState() => _PieceSheetState();
}

class _PieceSheetState extends State<_PieceSheet> {
  late final _c = TextEditingController(text: widget.data.game.text(widget.piece));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.piece;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${p.word}: ${p.name}', style: context.type.title),
        const SizedBox(height: SpaceTokens.s),
        Body(p.prompt),
        const SizedBox(height: SpaceTokens.sm),
        HandField(controller: _c, placeholder: p.isList ? 'one per line' : 'in your own words', minHeight: 120, autofocus: true),
        const SizedBox(height: SpaceTokens.l),
        InkButton(
          'keep it',
          onPressed: () async {
            await widget.data.setPiece(p, _c.text);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

/// "Monday, 30 November".
String longDate(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatFullDate(d);
